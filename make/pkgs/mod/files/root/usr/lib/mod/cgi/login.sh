login_set_ip() {
	login_ip="$REMOTE_ADDR"
	[ "$MOD_HTTPD_NEWLOGIN" != "yes" ] && return 0
	[ -z "$MOD_HTTPD_TRUSTED" ] && return 0
	[ -z "$HTTP_X_FORWARDED_FOR" ] && return 0

	local peer="${REMOTE_ADDR}"
	peer="${peer#\[}"
	peer="${peer%\]}"
	[ "${peer#::ffff:}" != "$MOD_HTTPD_TRUSTED" ] && return 0

	login_ip="$HTTP_X_FORWARDED_FOR"
}

# validate login, renew "timer"
checklogin() {
login_set_ip
SENDSID=""
_CGI_CSRF_TOKEN=""
SID="$(echo "$HTTP_COOKIE" | sed -n "s%.*SID=\([^\; ]*\).*%\1%p")"
# SIDs are 32 hex digits
[ "${#SID}" = 32 ] || SID=""
case $SID in *[!0123456789abcdef]*) SID="" ;; esac
local idfile="/tmp/.webcfg.${_CGI_CSRF_SCOPE:-default}.$SID.sid"
local token="$(grep '^CSRF=' "$idfile" 2>/dev/null)"
case $token in
	CSRF=*[!0123456789abcdef]*) token="" ;;
	CSRF=*) token="${token#CSRF=}" ;;
	*) token="" ;;
esac
local timeout="${MOD_HTTPD_SESSIONTIMEOUT:-600}"
local mtime expired=1
case $timeout in ''|*[!0123456789]*) timeout=600 ;; esac
if [ -n "$SID" ] && [ -f "$idfile" ] && [ "${#token}" == "64" ]; then
	mtime="$(date -r "$idfile" +%s 2>/dev/null)"
	if [ -n "$mtime" ] && { [ "$timeout" -eq 0 ] || [ "$(( $(date +%s) - mtime ))" -le "$timeout" ]; }; then
		expired=0
	fi
fi
if [ "$expired" != "0" ]; then
	[ -n "$SID" ] && rm -f "$idfile"
elif [ "$MOD_HTTPD_LOCKING" == "no" ] || { [ -n "$login_ip" ] && [ "$(sed -n 's/^HOST=//p' "$idfile" 2>/dev/null)" == "$login_ip" ]; }; then
	if touch -c "$idfile"; then
		_CGI_CSRF_TOKEN="$token"
		isauth=1
		return 0
	fi
fi
isauth=0
SENDSID="$(LC_ALL=C tr -dc 'a-f0-9' < /dev/urandom | head -c 32)"
return 1
}
