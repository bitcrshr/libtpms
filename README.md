# libtpms

A Zig package to build [libtpms](https://github.com/stefanberger/libtpms) with the Zig build system with all dependencies *also* built with Zig and statically linked.

> [!WARNING]
> This is a **work in progress!** While it does compile, there is much left to do and it should not yet be used
> in production or secure contexts.

Once finished, would like to sneak it into [allyourcodebase](https://github.com/allyourcodebase).



### TODO
- [x] Get it to compile
- [x] Replicate autoconf process
- [ ] ~Port integration tests to Zig (1/9 done)~ BAD IDEA!!
- [x] Get all tests to pass
- [ ] Make configurable via build options
- [ ] Finish tweaks to other allyourcodebase dependencies
- [ ] GitHub Action for running tests and compiling for various targets
- [ ] Maybe create Zig bindings in separate repo
- [ ] Cleanup, optimize
