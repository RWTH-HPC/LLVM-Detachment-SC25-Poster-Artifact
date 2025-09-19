help([==[

Description
===========
C, C++, Objective-C compiler, based on LLVM.  Does not
 include C++ standard library -- use libstdc++ from GCC.


More information
================
 - Homepage: https://clang.llvm.org/
]==])

whatis([==[Description: C, C++, Objective-C compiler, based on LLVM.  Does not
 include C++ standard library -- use libstdc++ from GCC.]==])
whatis([==[Homepage: https://clang.llvm.org/]==])
whatis([==[URL: https://clang.llvm.org/]==])

local root = "$HOME/software/llvm-event/"

conflict("Clang")

if not ( isloaded("GCCcore/13.3.0") ) then
    load("GCCcore/13.3.0")
end

if not ( isloaded("hwloc") ) then
    load("hwloc")
end

if not ( isloaded("libffi") ) then
    load("libffi")
end

if not ( isloaded("libarchive") ) then
    load("libarchive")
end

if not ( isloaded("CUDA/12.6.3") ) then
    load("CUDA/12.6.3")
end

if not ( isloaded("GCC") ) then
    load("GCC")
end

--if not ( isloaded("libxml2/2.11.4") ) then
--    load("libxml2/2.11.4")
--end

if not ( isloaded("binutils") ) then
    load("binutils")
end

if not ( isloaded("gzip") ) then
    load("gzip")
end

if not ( isloaded("zlib") ) then
    load("zlib")
end

--if not ( isloaded("numactl/2.0.16") ) then
--    load("numactl/2.0.16")
--end

if not ( isloaded("ncurses") ) then
    load("ncurses")
end

if not ( isloaded("bzip2") ) then
    load("bzip2")
end

if not ( isloaded("lz4") ) then
    load("lz4")
end

if not ( isloaded("UCX") ) then
    load("UCX")
end

if not ( isloaded("libpciaccess") ) then
    load("libpciaccess")
end

if not ( isloaded("GMP") ) then
    load("GMP")
end

if not ( isloaded("XZ") ) then
    load("XZ")
end

if not ( isloaded("zstd") ) then
    load("zstd")
end

if not ( isloaded("Z3") ) then
    load("Z3")
end

if not ( isloaded("OpenSSL") ) then
    load("OpenSSL")
end

if not ( isloaded("elfutils") ) then
    load("elfutils")
end

prepend_path("CMAKE_PREFIX_PATH", root)
prepend_path("LD_LIBRARY_PATH", pathJoin(root, "lib"))
prepend_path("LD_LIBRARY_PATH", pathJoin(root, "lib/x86_64-unknown-linux-gnu"))
prepend_path("MANPATH", pathJoin(root, "share/man"))
prepend_path("PATH", pathJoin(root, "bin"))
prepend_path("XDG_DATA_DIRS", pathJoin(root, "share"))

prepend_path("CPATH", pathJoin(root, "include"))
prepend_path("C_INCLUDE_PATH", pathJoin(root, "include"))
prepend_path("CPLUS_INCLUDE_PATH", pathJoin(root, "include"))
setenv("ASAN_SYMBOLIZER_PATH", pathJoin(root, "/bin/llvm-symbolizer"))
