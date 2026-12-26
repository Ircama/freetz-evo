#!/bin/sh

# Ensure standard system directories are in PATH (busybox applets like md5sum,
# tr, head etc. live under /usr/bin which may not be in PATH during early CGI
# execution if /var/env.mod.daemon hasn't been loaded yet)
export PATH="${PATH:-/bin:/sbin:/usr/bin:/usr/sbin}"

. /mod/etc/conf/mod.cfg
. /usr/lib/mod/cgi/validation.sh
. /usr/lib/mod/cgi/login.sh
login_set_ip

WRONGPW=0

SID="$(echo "$HTTP_COOKIE" | sed -n "s%.*SID=\([^\; ]*\).*%\1%p")"
[ "${#SID}" != "32" ] && SID=""
case $SID in *[!0123456789abcdef]*) SID="" ;; esac

sidfile="/tmp/.webcfg.${_CGI_CSRF_SCOPE:-default}.$SID"
ID_IP=$(cat "$sidfile.tmp" 2>/dev/null)
IP=${ID_IP#*#}
eval "$(modcgi hash:subpage login)"
mkdir -p /tmp/flash/mod 2>/dev/null
[ -f /tmp/flash/mod/webmd5 ] || echo "465d0ff27bb239292778dc3a0c2f28d9" > /tmp/flash/mod/webmd5
UPWHASH="$(cat /tmp/flash/mod/webmd5)"

lastacc="$(date -r "$sidfile.tmp" +%s 2>/dev/null)"
[ -n "$lastacc" ] && lastacc=$(( $(date +%s) - lastacc ))

. /usr/lib/mod/cgi/csrf.sh

login_check_password() {
	flock -n 9 || csrf_error '429 Too Many Requests' 'Please try again later.'
	local myhash="$(echo -n "$SID$UPWHASH" | md5sum | sed 's/ .*//')"
	[ -n "$myhash" ] && [ "$LOGIN_HASH" == "$myhash" ] && return 0
	sleep 1
	return 1
} 9>>"/tmp/.webcfg.${_CGI_CSRF_SCOPE:-default}.lock"

if [ -n "$SID" ] && [ -n "$UPWHASH" ] && [ -n "$lastacc" ] && [ "$lastacc" -ge 0 ] && [ "$lastacc" -lt 600 ] && [ "$login_ip" == "$IP" ] && login_check_password; then
	token="$(csrf_generate)"
	[ "${#token}" == "64" ] || csrf_error '503 Service Unavailable' 'Cannot create CSRF token.'
	umask 077
	session_dir="$sidfile.sid.$$"
	mkdir "$session_dir" || csrf_error '503 Service Unavailable' 'Cannot create login session.'
	session_file="$session_dir/session"
	trap 'rm -f "$session_file"; rmdir "$session_dir"' EXIT
	{
		echo "CSRF=$token"
		echo -n "TICK=" ; date +%s
		echo -n "DATE=" ; date '+%Y-%m-%dT%H:%M:%S%z'
		echo "HOST=$login_ip"
		echo "USER=$HTTP_USER_AGENT"
	} > "$session_file" || csrf_error '503 Service Unavailable' 'Cannot create login session.'
	ln "$session_file" "$sidfile.sid" 2>/dev/null || [ -s "$sidfile.sid" ] || csrf_error '503 Service Unavailable' 'Cannot create login session.'
	rm -f "$sidfile.tmp"
	_CGI_CSRF_SCOPE="${_CGI_CSRF_SCOPE:-default}" mod-sessions clean
else
	SENDSID=""
	QUERY_STRING=""
	WRONGPW=1
	. /usr/mww/cgi-bin/login_page.sh
	exit
fi
# still default-PW "freetz"? Change
if [ "$UPWHASH" == "465d0ff27bb239292778dc3a0c2f28d9" ]; then
	. /usr/lib/libmodredir.sh
	redirect_302 /cgi-bin/pwchange.cgi
	exit
fi
#. $PWD/index.cgi

subpage="$(echo "$LOGIN_SUBPAGE" | sed 's/^\/*//;s/&.*//;s/[^-_a-zA-Z0-9\.\/]//g;s/\.\.//g;s#^/*##')"
[ "$subpage" == "cgi-bin/login.cgi" -o "$subpage" == "cgi-bin/logout.cgi" ] && subpage=''
. /usr/lib/libmodredir.sh
# Re-assert cookie on the redirect response — honour MOD_HTTPD_NO_COOKIE policy
[ "$MOD_HTTPD_SECURE" == "yes" ] && SECURE=";Secure" || SECURE=""
if [ "$MOD_HTTPD_NO_COOKIE" = yes ]; then
	printf "Set-Cookie: SID=$SID;Path=/;HttpOnly;SameSite=Strict$SECURE\r\n"
else
	printf "Set-Cookie: SID=$SID;Path=/;Max-Age=86400;HttpOnly;SameSite=Strict$SECURE\r\n"
fi
redirect "/$subpage"

