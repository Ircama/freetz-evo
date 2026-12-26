# Version selection based on menuconfig
ifeq ($(strip $(FREETZ_PACKAGE_PHP_VERSION_8_4)),y)
$(call PKG_INIT_BIN,8.4.29)
$(PKG)_HASH:=f9b561a9990affaf48d0bec376a6b8c15c3324db0eac178b2a90a31bd285db47
else ifeq ($(strip $(FREETZ_PACKAGE_PHP_VERSION_8_5)),y)
$(call PKG_INIT_BIN,8.5.14)
$(PKG)_HASH:=1aa2b57cb65747377cb76c54c21780b6fb5b1906af431f8e2812e5ab3435e17e
else
$(call PKG_INIT_BIN,8.6.1)
$(PKG)_HASH:=0f10e14e6ba8727db99623ec63f71db63f7057bb64553b6da5b6332673cb95dd
endif
$(PKG)_SOURCE:=$(pkg)-$($(PKG)_VERSION).tar.xz
$(PKG)_SITE:=https://www.php.net/distributions,https://de.php.net/distributions,https://de2.php.net/distributions
### WEBSITE:=https://www.php.net/
### MANPAGE:=https://www.php.net/manual/en/
### CHANGES:=https://www.php.net/ChangeLog-8.php
### CVSREPO:=https://github.com/php/php-src

$(PKG)_REBUILD_SUBOPTS+=FREETZ_PACKAGE_PHP_VERSION_8_4 FREETZ_PACKAGE_PHP_VERSION_8_5 FREETZ_PACKAGE_PHP_VERSION_8_6

# Version-specific patches directory
$(PKG)_CONDITIONAL_PATCHES+=$(call GET_MAJOR_VERSION,$($(PKG)_VERSION))

# Regenerate configure from configure.ac (upstream Freetz-NG parity).
# Required so that the 200-copy_file_range-check.patch which patches
# configure.ac takes effect. PHP 8.x buildconf --force only needs
# autoconf/autoheader (autoconf-host 2.73); no bison/re2c required.
$(PKG)_CONFIGURE_PRE_CMDS += ./buildconf --force $(SILENT);

$(PKG)_BINARY:=$($(PKG)_DIR)/sapi/cgi/php-cgi
$(PKG)_TARGET_BINARY:=$($(PKG)_DEST_DIR)/usr/bin/php-cgi

$(PKG)_CLI_BINARY:=$($(PKG)_DIR)/sapi/cli/php
$(PKG)_CLI_TARGET_BINARY:=$($(PKG)_DEST_DIR)/usr/bin/php

$(PKG)_FPM_BINARY:=$($(PKG)_DIR)/sapi/fpm/php-fpm
$(PKG)_FPM_TARGET_BINARY:=$($(PKG)_DEST_DIR)/usr/sbin/php-fpm

$(PKG)_APXS2_BINARY:=$($(PKG)_DIR)/libs/libphp.so
$(PKG)_APXS2_TARGET_BINARY:=$($(PKG)_DEST_DIR)/usr/lib/apache2/libphp.so

$(PKG)_STARTLEVEL=90

PHP_EXTRA_CFLAGS:=-ffunction-sections -fdata-sections
PHP_EXTRA_LDFLAGS:=-Wl,--gc-sections
ifeq ($(strip $(FREETZ_PACKAGE_PHP_STATIC)),y)
PHP_EXTRA_LDFLAGS+=-all-static
endif

$(PKG)_DEPENDS_ON+=pcre2
$(PKG)_CONFIGURE_OPTIONS+=--with-external-pcre="$(TARGET_TOOLCHAIN_STAGING_DIR)/usr"
$(PKG)_CONFIGURE_OPTIONS+=$(if $(FREETZ_PACKAGE_PHP_WITH_PCRE2_JIT),--with-pcre-jit,--without-pcre-jit)

$(PKG)_CONFIGURE_OPTIONS+=$(if $(FREETZ_PACKAGE_PHP_WITH_BCMATH),--enable-bcmath,--disable-bcmath)

ifeq ($(strip $(FREETZ_PACKAGE_PHP_WITH_BZ2)),y)
$(PKG)_DEPENDS_ON+=bzip2
$(PKG)_CONFIGURE_OPTIONS+=--with-bz2="$(TARGET_TOOLCHAIN_STAGING_DIR)/usr"
else
$(PKG)_CONFIGURE_OPTIONS+=--without-bz2
endif

$(PKG)_CONFIGURE_OPTIONS+=$(if $(FREETZ_PACKAGE_PHP_WITH_CALENDAR),--enable-calendar,--disable-calendar)

$(PKG)_CONFIGURE_OPTIONS+=$(if $(FREETZ_PACKAGE_PHP_WITH_CTYPE),--enable-ctype,--disable-ctype)

$(PKG)_CONFIGURE_OPTIONS+=--enable-cli
$(PKG)_EXCLUDED+=$(if $(FREETZ_PACKAGE_PHP_cli),,usr/bin/php)

ifeq ($(strip $(FREETZ_PACKAGE_PHP_fpm)),y)
$(PKG)_CONFIGURE_OPTIONS+=--enable-fpm
$(PKG)_CONFIGURE_OPTIONS+=--with-fpm-user=nobody
$(PKG)_CONFIGURE_OPTIONS+=--with-fpm-group=nobody
else
$(PKG)_CONFIGURE_OPTIONS+=--disable-fpm
$(PKG)_EXCLUDED+=usr/sbin/php-fpm
endif

ifeq ($(strip $(FREETZ_PACKAGE_PHP_apxs2)),y)
$(PKG)_DEPENDS_ON+=apache2
$(PKG)_CONFIGURE_OPTIONS+=--with-apxs2="$(TARGET_TOOLCHAIN_STAGING_DIR)/usr/bin/apxs"
endif

ifeq ($(strip $(FREETZ_PACKAGE_PHP_WITH_CURL)),y)
$(PKG)_REBUILD_SUBOPTS += $(filter FREETZ_LIB_libcurl_%,$(CURL_REBUILD_SUBOPTS))
$(PKG)_DEPENDS_ON+=curl
$(PKG)_CONFIGURE_OPTIONS+=--with-curl="$(TARGET_TOOLCHAIN_STAGING_DIR)/usr"
endif

$(PKG)_CONFIGURE_OPTIONS+=$(if $(FREETZ_PACKAGE_PHP_WITH_EXIF),--enable-exif,--disable-exif)

$(PKG)_CONFIGURE_OPTIONS+=$(if $(FREETZ_PACKAGE_PHP_WITH_FILEINFO),--enable-fileinfo,--disable-fileinfo)

ifeq ($(strip $(FREETZ_PACKAGE_PHP_WITH_FFI)),y)
$(PKG)_DEPENDS_ON+=libffi
$(PKG)_CONFIGURE_OPTIONS+=--with-ffi
else
$(PKG)_CONFIGURE_OPTIONS+=--without-ffi
endif

$(PKG)_CONFIGURE_OPTIONS+=$(if $(FREETZ_PACKAGE_PHP_WITH_FTP),--enable-ftp,--disable-ftp)

ifeq ($(strip $(FREETZ_PACKAGE_PHP_WITH_GD)),y)
$(PKG)_DEPENDS_ON+=libgd
# PHP 8.4+/8.5 requires the external libgd (bundled libgd removed in PHP 8.5);
# configure finds it via pkg-config (gdlib.pc provided by the libgd package)
$(PKG)_CONFIGURE_OPTIONS+=--enable-gd
$(PKG)_CONFIGURE_OPTIONS+=--with-external-gd
endif

ifeq ($(strip $(FREETZ_PACKAGE_PHP_WITH_GETTEXT)),y)
$(PKG)_DEPENDS_ON+=gettext
$(PKG)_CONFIGURE_OPTIONS+=--with-gettext="$(TARGET_TOOLCHAIN_STAGING_DIR)/usr"
endif

ifeq ($(strip $(FREETZ_PACKAGE_PHP_WITH_ICONV)),y)
$(PKG)_CONFIGURE_OPTIONS+=--with-iconv
$(PKG)_CONFIGURE_ENV += PKG_CONFIG_PATH="$(TARGET_TOOLCHAIN_STAGING_DIR)/local/lib/pkgconfig:$(TARGET_TOOLCHAIN_STAGING_DIR)/usr/local/lib/pkgconfig:$(TARGET_TOOLCHAIN_STAGING_DIR)/usr/lib/pkgconfig"
$(PKG)_CONFIGURE_ENV+=ac_cv_func_iconv=$(if $(FREETZ_PACKAGE_PHP_WITH_LIBICONV),no,yes)
$(PKG)_CONFIGURE_ENV+=ac_cv_func_libiconv=$(if $(FREETZ_PACKAGE_PHP_WITH_LIBICONV),yes,no)
ifeq ($(strip $(FREETZ_PACKAGE_PHP_WITH_LIBICONV)),y)
$(PKG)_DEPENDS_ON+=iconv
$(PKG)_CONFIGURE_ENV+=iconv_impl_name=gnu_libiconv
$(PKG)_CONFIGURE_OPTIONS+=--with-iconv-dir="$(TARGET_TOOLCHAIN_STAGING_DIR)$(LIBICONV_PREFIX)"
PHP_EXTRA_LDFLAGS+=-L$(TARGET_TOOLCHAIN_STAGING_DIR)$(LIBICONV_PREFIX)/lib -liconv
else
$(PKG)_CONFIGURE_ENV+=ICONV_IN_LIBC_DIR="$(TARGET_TOOLCHAIN_STAGING_DIR)/usr"
$(PKG)_CONFIGURE_OPTIONS+=--with-iconv-dir="$(TARGET_TOOLCHAIN_STAGING_DIR)/usr"
endif
else
$(PKG)_CONFIGURE_OPTIONS+=--without-iconv
endif

# PKG_CONFIG_PATH must include staging dir for PHP 8.5+ which uses pkg-config
# to find libxml2 (--with-libxml-dir was dropped in PHP 8.5)
$(PKG)_CONFIGURE_ENV += PKG_CONFIG_PATH="$(TARGET_TOOLCHAIN_STAGING_DIR)/usr/lib/pkgconfig"

ifeq ($(strip $(FREETZ_PACKAGE_PHP_WITH_LIBXML)),y)
$(PKG)_DEPENDS_ON+=libxml2
$(PKG)_CONFIGURE_OPTIONS+=--with-libxml-dir="$(TARGET_TOOLCHAIN_STAGING_DIR)/usr"
# Provide LIBXML_CFLAGS/LIBS as fallback to bypass pkg-config (needed when
# libxml-2.0.pc is not installed in staging dir by libxml2 build)
$(PKG)_CONFIGURE_ENV += LIBXML_CFLAGS="-I$(TARGET_TOOLCHAIN_STAGING_DIR)/usr/include/libxml2"
$(PKG)_CONFIGURE_ENV += LIBXML_LIBS="-L$(TARGET_TOOLCHAIN_STAGING_DIR)/usr/lib -lxml2"
endif
$(PKG)_CONFIGURE_OPTIONS+=--without-libexpat-dir
PHP_XML_SUPPORT:=$(if $(FREETZ_PACKAGE_PHP_WITH_LIBXML),enable,disable)
$(PKG)_CONFIGURE_OPTIONS+=--$(PHP_XML_SUPPORT)-xml
$(PKG)_CONFIGURE_OPTIONS+=--$(PHP_XML_SUPPORT)-libxml
$(PKG)_CONFIGURE_OPTIONS+=--$(if $(FREETZ_PACKAGE_PHP_WITH_DOM),enable,disable)-dom
$(PKG)_CONFIGURE_OPTIONS+=--$(PHP_XML_SUPPORT)-simplexml
$(PKG)_CONFIGURE_OPTIONS+=--$(PHP_XML_SUPPORT)-xmlreader
$(PKG)_CONFIGURE_OPTIONS+=--$(PHP_XML_SUPPORT)-xmlwriter

$(PKG)_CONFIGURE_OPTIONS+=$(if $(FREETZ_PACKAGE_PHP_WITH_PCNTL),--enable-pcntl,--disable-pcntl)

$(PKG)_CONFIGURE_OPTIONS+=$(if $(FREETZ_PACKAGE_PHP_WITH_PHAR),--enable-phar,--disable-phar)

$(PKG)_CONFIGURE_OPTIONS+=$(if $(FREETZ_PACKAGE_PHP_WITH_POSIX),--enable-posix,--disable-posix)

ifeq ($(strip $(FREETZ_PACKAGE_PHP_WITH_READLINE)),y)
$(PKG)_DEPENDS_ON+=readline ncurses
$(PKG)_CONFIGURE_OPTIONS+=--with-readline="$(TARGET_TOOLCHAIN_STAGING_DIR)/usr"
else
$(PKG)_CONFIGURE_OPTIONS+=--without-readline
endif

$(PKG)_CONFIGURE_OPTIONS+=$(if $(FREETZ_PACKAGE_PHP_WITH_SESSION),--enable-session,--disable-session)

$(PKG)_CONFIGURE_OPTIONS+=$(if $(FREETZ_PACKAGE_PHP_WITH_SHMOP),--enable-shmop,--disable-shmop)

$(PKG)_CONFIGURE_OPTIONS+=$(if $(FREETZ_PACKAGE_PHP_WITH_SOCKETS),--enable-sockets,--disable-sockets)

$(PKG)_CONFIGURE_OPTIONS+=--without-sqlite

ifeq ($(strip $(FREETZ_PACKAGE_PHP_WITH_SQLITE3)),y)
$(PKG)_DEPENDS_ON+=sqlite
$(PKG)_CONFIGURE_OPTIONS+=--with-sqlite3="$(TARGET_TOOLCHAIN_STAGING_DIR)/usr"
$(PKG)_CONFIGURE_OPTIONS+=--with-pdo-sqlite="$(TARGET_TOOLCHAIN_STAGING_DIR)/usr"
else
$(PKG)_CONFIGURE_OPTIONS+=--without-sqlite3
$(PKG)_CONFIGURE_OPTIONS+=--without-pdo-sqlite
endif

ifeq ($(strip $(FREETZ_PACKAGE_PHP_WITH_OPENSSL)),y)
$(PKG)_REBUILD_SUBOPTS += FREETZ_OPENSSL_SHORT_VERSION
$(PKG)_REBUILD_SUBOPTS += FREETZ_LIB_libcrypto_WITH_RC4
$(PKG)_DEPENDS_ON+=openssl
$(PKG)_CONFIGURE_OPTIONS+=--with-openssl="$(TARGET_TOOLCHAIN_STAGING_DIR)/usr"
ifeq ($(strip $(FREETZ_PACKAGE_PHP_STATIC)),y)
PHP_LIBS+=$(OPENSSL_LIBCRYPTO_EXTRA_LIBS)
endif
endif

PHP_SYSVIPC_SUPPORT:=$(if $(FREETZ_PACKAGE_PHP_WITH_SYSVIPC),enable,disable)
$(PKG)_CONFIGURE_OPTIONS+=--$(PHP_SYSVIPC_SUPPORT)-sysvsem
$(PKG)_CONFIGURE_OPTIONS+=--$(PHP_SYSVIPC_SUPPORT)-sysvshm
$(PKG)_CONFIGURE_OPTIONS+=--$(PHP_SYSVIPC_SUPPORT)-sysvmsg

ifeq ($(strip $(FREETZ_PACKAGE_PHP_WITH_ZLIB)),y)
$(PKG)_DEPENDS_ON+=zlib
$(PKG)_CONFIGURE_OPTIONS+=--with-zlib
$(PKG)_CONFIGURE_OPTIONS+=--with-zlib-dir="$(TARGET_TOOLCHAIN_STAGING_DIR)/usr"
else
$(PKG)_CONFIGURE_OPTIONS+=--without-zlib
endif

ifeq ($(strip $(FREETZ_PACKAGE_PHP_WITH_ZIP)),y)
$(PKG)_DEPENDS_ON+=libzip
# PHP 8.x uses --with-zip (bundled libzip removed in PHP 8.0, --enable-zip obsolete)
$(PKG)_CONFIGURE_OPTIONS+=--with-zip
endif

# MySQLi/PDO-MySQL via the built-in mysqlnd driver (upstream Freetz-NG parity;
# no external libmysqlclient/libmariadb client library needed)
ifeq ($(strip $(FREETZ_PACKAGE_PHP_WITH_MYSQLI)),y)
$(PKG)_CONFIGURE_OPTIONS+=--with-mysqli
$(PKG)_CONFIGURE_OPTIONS+=--with-pdo-mysql
else
$(PKG)_CONFIGURE_OPTIONS+=--without-mysqli
$(PKG)_CONFIGURE_OPTIONS+=--without-pdo-mysql
endif

$(PKG)_REBUILD_SUBOPTS+=FREETZ_PACKAGE_PHP_STATIC
$(PKG)_REBUILD_SUBOPTS+=FREETZ_PACKAGE_PHP_fpm
$(PKG)_REBUILD_SUBOPTS+=FREETZ_PACKAGE_PHP_apxs2
$(PKG)_REBUILD_SUBOPTS+=FREETZ_PACKAGE_PHP_WITH_BCMATH
$(PKG)_REBUILD_SUBOPTS+=FREETZ_PACKAGE_PHP_WITH_BZ2
$(PKG)_REBUILD_SUBOPTS+=FREETZ_PACKAGE_PHP_WITH_CALENDAR
$(PKG)_REBUILD_SUBOPTS+=FREETZ_PACKAGE_PHP_WITH_CTYPE
$(PKG)_REBUILD_SUBOPTS+=FREETZ_PACKAGE_PHP_WITH_CURL
$(PKG)_REBUILD_SUBOPTS+=FREETZ_PACKAGE_PHP_WITH_DOM
$(PKG)_REBUILD_SUBOPTS+=FREETZ_PACKAGE_PHP_WITH_EXIF
$(PKG)_REBUILD_SUBOPTS+=FREETZ_PACKAGE_PHP_WITH_FILEINFO
$(PKG)_REBUILD_SUBOPTS+=FREETZ_PACKAGE_PHP_WITH_FFI
$(PKG)_REBUILD_SUBOPTS+=FREETZ_PACKAGE_PHP_WITH_FTP
$(PKG)_REBUILD_SUBOPTS+=FREETZ_PACKAGE_PHP_WITH_GD
$(PKG)_REBUILD_SUBOPTS+=FREETZ_PACKAGE_PHP_WITH_GETTEXT
$(PKG)_REBUILD_SUBOPTS+=FREETZ_PACKAGE_PHP_WITH_ICONV FREETZ_PACKAGE_PHP_WITH_LIBICONV
$(PKG)_REBUILD_SUBOPTS+=FREETZ_PACKAGE_PHP_WITH_LIBXML
$(PKG)_REBUILD_SUBOPTS+=FREETZ_PACKAGE_PHP_WITH_LIBXML2_HTML FREETZ_LIB_libxml2_WITH_HTML
$(PKG)_REBUILD_SUBOPTS+=FREETZ_PACKAGE_PHP_WITH_LIBXML2_FULL FREETZ_LIB_libxml2_WITH_RELAXNG
$(PKG)_REBUILD_SUBOPTS+=FREETZ_PACKAGE_PHP_WITH_MBSTRING
$(PKG)_REBUILD_SUBOPTS+=FREETZ_PACKAGE_PHP_WITH_MYSQLI
$(PKG)_REBUILD_SUBOPTS+=FREETZ_PACKAGE_PHP_WITH_OPCACHE
$(PKG)_REBUILD_SUBOPTS+=FREETZ_PACKAGE_PHP_WITH_OPENSSL
$(PKG)_REBUILD_SUBOPTS+=FREETZ_PACKAGE_PHP_WITH_PCNTL
$(PKG)_REBUILD_SUBOPTS+=FREETZ_PACKAGE_PHP_WITH_PHAR
$(PKG)_REBUILD_SUBOPTS+=FREETZ_PACKAGE_PHP_WITH_POSIX
$(PKG)_REBUILD_SUBOPTS+=FREETZ_PACKAGE_PHP_WITH_READLINE
$(PKG)_REBUILD_SUBOPTS+=FREETZ_PACKAGE_PHP_WITH_PDO
$(PKG)_REBUILD_SUBOPTS+=FREETZ_PACKAGE_PHP_WITH_PDO_SQLITE
$(PKG)_REBUILD_SUBOPTS+=FREETZ_PACKAGE_PHP_WITH_SESSION
$(PKG)_REBUILD_SUBOPTS+=FREETZ_PACKAGE_PHP_WITH_SHMOP
$(PKG)_REBUILD_SUBOPTS+=FREETZ_PACKAGE_PHP_WITH_SIMPLEXML
$(PKG)_REBUILD_SUBOPTS+=FREETZ_PACKAGE_PHP_WITH_SOCKETS
$(PKG)_REBUILD_SUBOPTS+=FREETZ_PACKAGE_PHP_WITH_SQLITE3
$(PKG)_REBUILD_SUBOPTS+=FREETZ_PACKAGE_PHP_WITH_SYSVIPC
$(PKG)_REBUILD_SUBOPTS+=FREETZ_PACKAGE_PHP_WITH_ZLIB
$(PKG)_REBUILD_SUBOPTS+=FREETZ_PACKAGE_PHP_WITH_ZIP
$(PKG)_REBUILD_SUBOPTS+=FREETZ_PACKAGE_PHP_OMIT_PHPINFO_CONFIGURE
$(PKG)_REBUILD_SUBOPTS+=FREETZ_TARGET_IPV6_SUPPORT

$(PKG)_CONFIGURE_ENV+=php_cv_sizeof_ssize_t=4
$(PKG)_CONFIGURE_ENV+=php_cv_sizeof_ptrdiff_t=4
$(PKG)_CONFIGURE_ENV+=ac_cv_c_bigendian_php=$(if $(FREETZ_TARGET_ARCH_BE),yes,no)
$(PKG)_CONFIGURE_ENV+=php_cv_sizeof_intmax_t=8
$(PKG)_CONFIGURE_ENV+=ac_cv_func_fnmatch_works=no
$(PKG)_CONFIGURE_ENV+=ac_cv_func_getaddrinfo=yes
$(PKG)_CONFIGURE_ENV+=ac_cv_func_sigsetjmp=yes
$(PKG)_CONFIGURE_ENV+=ac_cv_c_stack_direction=-1
$(PKG)_CONFIGURE_ENV+=ac_cv_ebcdic=no
$(PKG)_CONFIGURE_ENV+=ac_cv_header_atomic_h=no
$(PKG)_CONFIGURE_ENV+=ac_cv_header_stdc=yes
$(PKG)_CONFIGURE_ENV+=ac_cv_func_memcmp_clean=no
$(PKG)_CONFIGURE_ENV+=ac_cv_func_utime_null=no
$(PKG)_CONFIGURE_ENV+=ac_cv_time_r_type=POSIX
$(PKG)_CONFIGURE_ENV+=ac_cv_what_readdir_r=POSIX
$(PKG)_CONFIGURE_ENV+=ac_cv_write_stdout=yes
$(PKG)_CONFIGURE_ENV+=php_cv_func_copy_file_range=no
$(PKG)_CONFIGURE_ENV+=ac_cv_lib_gd_gdImageCreateFromXpm=no
$(PKG)_CONFIGURE_ENV+=ac_cv_lib_png_png_write_image=yes
$(PKG)_CONFIGURE_ENV+=cookie_io_functions_use_off64_t=yes
$(PKG)_CONFIGURE_ENV+=lt_cv_prog_gnu_ldcxx=yes
$(PKG)_CONFIGURE_ENV+=lt_cv_path_NM="$(TARGET_NM) -B"

$(PKG)_CONFIGURE_PRE_CMDS+=$(SED) -i -r -e 's,pdo_cv_inc_path,php_pdo_inc_path,g' ./configure;

$(PKG)_CONFIGURE_PRE_CMDS+=$(call PKG_PREVENT_RPATH_HARDCODING,./configure)
ifneq ($(strip $(FREETZ_TARGET_IPV6_SUPPORT)),y)
$(PKG)_CONFIGURE_OPTIONS+=--disable-ipv6
endif
$(PKG)_CONFIGURE_OPTIONS+=--enable-exif
$(PKG)_CONFIGURE_OPTIONS+=--enable-mbstring
# Provide ONIG_CFLAGS/LIBS as fallback to bypass pkg-config for PHP 8.5+
$(PKG)_CONFIGURE_ENV += ONIG_CFLAGS="-I$(TARGET_TOOLCHAIN_STAGING_DIR)/usr/include"
$(PKG)_CONFIGURE_ENV += ONIG_LIBS="-L$(TARGET_TOOLCHAIN_STAGING_DIR)/usr/lib -lonig"
$(PKG)_CONFIGURE_OPTIONS+=--disable-phar
$(PKG)_CONFIGURE_OPTIONS+=--disable-rpath
$(PKG)_CONFIGURE_OPTIONS+=--with-config-file-path=/tmp/flash/php
$(PKG)_CONFIGURE_OPTIONS+=--with-config-file-scan-dir=/tmp/flash/php/php.d
$(PKG)_CONFIGURE_OPTIONS+=--without-pear

# Apply optional phpinfo patch if enabled
ifeq ($(strip $(FREETZ_PACKAGE_PHP_OMIT_PHPINFO_CONFIGURE)),y)
$(PKG)_PATCH_POST_CMDS += patch -d $(abspath $($(PKG)_DIR)) -p0 < $(abspath $($(PKG)_MAKE_DIR)/patches/$(call GET_MAJOR_VERSION,$($(PKG)_VERSION))/optional/150-phpinfo_omit_configure_command.patch);
endif

$(PKG_SOURCE_DOWNLOAD)
$(PKG_UNPACKED)
$(PKG_CONFIGURED_CONFIGURE)

$($(PKG)_BINARY) $($(PKG)_CLI_BINARY) $($(PKG)_FPM_BINARY) $($(PKG)_APXS2_BINARY): $($(PKG)_DIR)/.configured
	$(SUBMAKE) -C $(PHP_DIR) \
		EXTRA_CFLAGS="$(PHP_EXTRA_CFLAGS)" \
		EXTRA_LDFLAGS_PROGRAM="$(PHP_EXTRA_LDFLAGS)" \
		ZEND_EXTRA_LIBS="$(PHP_LIBS)"

$($(PKG)_TARGET_BINARY): $($(PKG)_BINARY)
	$(INSTALL_BINARY_STRIP)

$($(PKG)_CLI_TARGET_BINARY): $($(PKG)_CLI_BINARY)
	$(INSTALL_BINARY_STRIP)

$($(PKG)_FPM_TARGET_BINARY): $($(PKG)_FPM_BINARY)
	$(INSTALL_BINARY_STRIP)

$($(PKG)_APXS2_TARGET_BINARY): $($(PKG)_APXS2_BINARY)
	$(INSTALL_BINARY_STRIP)

$(pkg):

$(pkg)-precompiled: $($(PKG)_TARGET_BINARY) $($(PKG)_CLI_TARGET_BINARY) $(if $(FREETZ_PACKAGE_PHP_fpm),$($(PKG)_FPM_TARGET_BINARY)) $(if $(FREETZ_PACKAGE_PHP_apxs2),$($(PKG)_APXS2_TARGET_BINARY))

$(pkg)-clean:
	-$(SUBMAKE) -C $(PHP_DIR) clean

$(pkg)-uninstall:
	$(RM) $(PHP_TARGET_BINARY) $(PHP_CLI_TARGET_BINARY) $(PHP_FPM_TARGET_BINARY) $(PHP_APXS2_TARGET_BINARY)

$(PKG_FINISH)
