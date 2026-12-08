PKG_CODE="SSTft2"
VERSION="2.14.3"
URL="https://download.savannah.gnu.org/releases/freetype/freetype-${VERSION}.tar.gz"
SHA256="e61b31ab26358b946e767ed7eb7f4bb2e507da1cfefeb7a8861ace7fd5c899a1"

build_freetype2() {
    banner "Building: freetype2 ${VERSION}"
    local staging_destination="${STAGING}/freetype2"
    rm -rf "$staging_destination" "${WORK}/freetype-${VERSION}"

    ensure_deps freetype2

    download "${URL}" "${SOURCES}/freetype-${VERSION}.tar.gz"
    verify_sha256 "${SOURCES}/freetype-${VERSION}.tar.gz" "${SHA256}"
    cd "$WORK" && tar xf "${SOURCES}/freetype-${VERSION}.tar.gz"

    std_cross_build freetype2 "${WORK}/freetype-${VERSION}" "$staging_destination" \
        --with-harfbuzz=no \
        --with-bzip2=no \
        --with-brotli=no \
        --enable-shared \
        --disable-static

    # Stage headers, libs, and pkgconfig for downstream (SDL2_ttf etc)
    cp -rP "${staging_destination}${PREFIX}/lib"/libfreetype.so* "${SYSROOT}${PREFIX}/lib/" 2>/dev/null || true
    cp -rP "${staging_destination}${PREFIX}/lib"/libfreetype.a   "${SYSROOT}${PREFIX}/lib/" 2>/dev/null || true
    cp -r  "${staging_destination}${PREFIX}/include"/* "${SYSROOT}${PREFIX}/include/" 2>/dev/null || true
    mkdir -p "${SYSROOT}${PREFIX}/lib/pkgconfig"
    cp "${staging_destination}${PREFIX}/lib/pkgconfig"/freetype*.pc \
        "${SYSROOT}${PREFIX}/lib/pkgconfig/" 2>/dev/null || true

    pkg_staging "${PKG_CODE}" "${VERSION}" "${staging_destination}" "${PACKAGES_DIR}/freetype2"
}
