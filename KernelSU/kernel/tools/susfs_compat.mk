# susfs selinux_hide feature
# old susfs won't have this manual hook
# and nongki 4.14- can't use simonpunk's hook for that
# check it, when there doesn't have, fallback to auto hook
ifeq ($(shell grep -q "ksu_selinux_hide_running" $(srctree)/security/selinux/hooks.c; echo $$?),0)
  $(info -- $(REPO_NAME)/susfs_feature_check: selinux_hide manual hook found)
  ccflags-y += -DKSU_COMPAT_HAS_SUSFS_FEATURE_SELINUX_HIDE
endif

# susfs's dev branch currently using post_execve_hook
# but in other branch, it still direcctly call ksu_install_su_fd
# to avoid install su fd repeatedly
ifeq ($(shell grep -q "ksu_install_su_fd" $(srctree)/fs/exec.c; echo $$?),0)
$(info -- $(REPO_NAME)/compat: ksu_install_su_fd direct call found)
ccflags-y += -DKSU_COMPAT_HAS_SUSFS_INSTALL_SU_FD_DIRECT_CALL
endif

# Only the pinned Lineage 4.9 ARM64 port has been reviewed for the NonGKI
# automatic SELinux hooks. prepare-sources.sh writes this marker after checking
# the kernel ABI and the adaptation patch; it does not certify device testing.
SUSFS_4_9_AUTO_REVIEWED := $(shell \
    test "$(VERSION).$(PATCHLEVEL)" = "4.9" && \
    test "$(CONFIG_ARM64)" = "y" && \
    test "$(CONFIG_KSU)" = "y" && \
    test "$(CONFIG_KALLSYMS_ALL)" = "y" && \
    grep -qx 'lineage-4.9-auto-v1' $(KSU_SRC)/.susfs-4.9-auto-reviewed 2>/dev/null && \
    grep -qx '\#define SUSFS_VERSION "v2.4.0"' $(srctree)/include/linux/susfs.h && \
    ! grep -Eq 'ksu_selinux_hide_running|ksu_hide_setprocattr|fake_state' \
        $(srctree)/security/selinux/hooks.c $(srctree)/security/selinux/selinuxfs.c && echo y)

ifeq ($(SUSFS_4_9_AUTO_REVIEWED),y)
$(info -- $(REPO_NAME): using reviewed Lineage 4.9 SUSFS automatic SELinux hooks)
ccflags-y += -DKSU_COMPAT_SUSFS_4_9_AUTO
else
$(error BakaSU 4.9 automatic SELinux adaptation requires reviewed source preparation.)
endif
