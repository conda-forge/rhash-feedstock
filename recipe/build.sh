#!/bin/sh

set -ex

if [ "${target_platform}" = win-64 ]; then
    # Restore the CRT aliases (read, strdup) omitted by -nostdlib.
    LDFLAGS="${LDFLAGS} -loldnames"
    # Select the Windows rules even if the shell reports its OS as MSYS.
    ./configure --prefix="${PREFIX}" --target=x86_64-w64-mingw32 \
        --extra-cflags="${CFLAGS}" --extra-ldflags="${LDFLAGS}" \
        --disable-openssl --disable-gettext

    # The MSVC-targeting Clang driver uses lld-link and a .lib import library.
    make -C librhash lib-shared LIBRHASH_IMPLIB=rhash.lib \
        'SHARED_LDFLAGS=$(LDFLAGS) -shared -Wl,-implib:$(LIBRHASH_IMPLIB) -lkernel32'
    make -C librhash install-lib-shared install-lib-headers LIBRHASH_IMPLIB=rhash.lib
    make -j"${CPU_COUNT}" LIBRHASH_PATH=librhash/rhash.lib \
        ADDLDFLAGS="${LDFLAGS} -lshell32 -lkernel32"
    make install-binary
else
    ./configure --prefix="${PREFIX}" --extra-cflags="${CFLAGS}" --extra-ldflags="${LDFLAGS}" --disable-openssl
    make -j"${CPU_COUNT}"
    make install
    make -C librhash install-lib-headers install-so-link
fi
