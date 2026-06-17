#!/bin/sh

id=""
password=""
service="default"
interface=""

probeURL="http://www.google.cn/generate_204"
loginURL="http://10.21.5.111/eportal/InterFace.do?method=login"

get_query_string() {
    headers=$(curl -sS -m 8 --interface "$interface" -D - -o /tmp/portal_probe.html "$probeURL")

    portal_url=$(echo "$headers" | grep -i '^Location:' | head -n 1 | sed 's/^[Ll]ocation:[[:space:]]*//;s/\r$//')

    if [ -z "$portal_url" ]; then
        portal_url=$(grep -o 'http://[^"'"'"'<> ]*eportal/index.jsp?[^"'"'"'<> ]*' /tmp/portal_probe.html | head -n 1 | sed 's/&amp;/\&/g')
    fi

    if [ -z "$portal_url" ]; then
        return 1
    fi

    queryString="${portal_url#*\?}"

    if [ "$queryString" = "$portal_url" ]; then
        return 1
    fi

    queryString=$(echo "$queryString" | sed 's/&amp;/\&/g')
    return 0
}

# 只检测指定接口，不检测默认网关
captiveReturnCode=$(curl -sS -m 5 --interface "$interface" -o /dev/null -w "%{http_code}" "$probeURL")

if [ "$captiveReturnCode" = "204" ]; then
    echo "Interface <$interface> has successfully certified! @ $(date +"%Y-%m-%d %H:%M:%S")"
    exit 0
fi

echo "Interface <$interface> not certified, http_code=$captiveReturnCode"

if ! get_query_string; then
    echo "Get queryString failed @ $(date +"%Y-%m-%d %H:%M:%S")"
    exit 1
fi

echo "queryString: $queryString"

loginPageURL="http://10.21.5.111/eportal/index.jsp?${queryString}"

q_encoded=$(echo "$queryString" | sed 's/&/%2526/g' | sed 's/=/%253D/g')

authResult=$(curl -sS -m 10 --interface "$interface" \
    -A "Mozilla/5.0 (Windows NT 10.0; Win64; x64)" \
    -e "$loginPageURL" \
    -d "userId=${id}&password=${password}&service=${service}&queryString=${q_encoded}&operatorPwd=&operatorUserId=&validcode=&passwordEncrypt=false" \
    "$loginURL")

echo "Raw response: $authResult"

result=$(echo "$authResult" | grep -o '"result":"[^"]*"' | cut -d'"' -f4)
message=$(echo "$authResult" | grep -o '"message":"[^"]*"' | cut -d'"' -f4)

if [ "$result" = "success" ]; then
    echo "Login <success> @ $(date +"%Y-%m-%d %H:%M:%S")"
else
    echo "Login <${result:-failed}> Message <${message:-no_response}> @ $(date +"%Y-%m-%d %H:%M:%S")"
fi
