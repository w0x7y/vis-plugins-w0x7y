# Copyright 1999-2026 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2

# ::gentoo's vis-0.9-r2 at upstream commit VIS_COMMIT (v0.9 + 538 commits, arch's 0.9.r538),
# plus vis-gitsigns' patch for win:text_pos and vis-cursorshape's, which sends each frame as one
# synchronized update. termkey and the tests are in the tree there

EAPI=8

VIS_COMMIT="bfef30aa995b3c8b8c9953da9d29f437ae255d1e"
LUA_COMPAT=( lua5-{2..4} )

inherit lua-single

SRC_URI="https://github.com/martanne/vis/archive/${VIS_COMMIT}.tar.gz -> ${P}.tar.gz"
S="${WORKDIR}/vis-${VIS_COMMIT}"
KEYWORDS="amd64 arm ~arm64 ~riscv x86"

DESCRIPTION="Modern, legacy free, simple yet efficient vim-like editor, with win:text_pos"
HOMEPAGE="https://github.com/martanne/vis https://github.com/w0x7y/vis-plugins-w0x7y"
LICENSE="ISC MIT"
SLOT="0"
IUSE="+acl +lua +ncurses selinux test tre"
REQUIRED_USE="lua? ( ${LUA_REQUIRED_USE} )"
RESTRICT="!test? ( test )"

# - Known to also work with NetBSD curses
DEPEND="
	acl? ( sys-apps/acl )
	lua? ( ${LUA_DEPS} )
	ncurses? ( sys-libs/ncurses:0= )
	selinux? ( sys-libs/libselinux )
	tre? ( dev-libs/tre )
"
RDEPEND="
	${DEPEND}
	app-eselect/eselect-vi
	lua? (
		$(lua_gen_cond_dep 'dev-lua/lpeg[${LUA_USEDEP}]')
	)
"
# lpeg: https://github.com/martanne/vis-test/issues/28
BDEPEND="
	virtual/pkgconfig
	test? (
		$(lua_gen_cond_dep 'dev-lua/lpeg[${LUA_USEDEP}]')
		$(lua_gen_cond_dep 'dev-lua/busted[${LUA_USEDEP}]')
	)
"

PATCHES=( "${FILESDIR}"/text_pos.patch "${FILESDIR}"/sync_output.patch )

pkg_setup() {
	use lua && lua-single_pkg_setup
}

src_prepare() {
	if use test; then
		# https://github.com/martanne/vis-test/issues/27 a Werror clone
		sed -i 's;|| strstr(output, "warning");;' test/core/ccan-config.c || die
	fi

	# no .git in the tarball for git describe
	sed -i "s|^VERSION = .*|VERSION = v0.9-538-g${VIS_COMMIT:0:8}|" Makefile || die
	sed -i 's|STRIP?=.*|STRIP=true|' Makefile || die
	sed -i 's|${DOCPREFIX}/vis|${DOCPREFIX}|' Makefile || die
	sed -i 's|DOCUMENTATION = LICENSE|DOCUMENTATION =|' Makefile || die

	default
}

src_configure() {
	local myconfargs=(
		--prefix="${EPREFIX}"/usr
		--docdir="${EPREFIX}"/usr/share/doc/${PF}
		--disable-lpeg-static
		$(use_enable acl)
		$(use_enable lua)
		$(use_enable ncurses curses)
		$(use_enable selinux)
		$(use_enable tre)
	)

	# shell script
	./configure "${myconfargs[@]}" || die
}

update_symlinks() {
	einfo "Calling eselect vi update --if-unset"
	eselect vi update --if-unset
}

pkg_postrm() {
	update_symlinks
}

pkg_postinst() {
	update_symlinks
}
