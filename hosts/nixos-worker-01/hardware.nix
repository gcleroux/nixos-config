{
  boot = {
    initrd.availableKernelModules = [
      "xhci_pci"
      "thunderbolt"
      "nvme"
      "usb_storage"
      "sd_mod"
    ];
    kernelModules = [ "kvm-intel" ];
    # The 2.5G USB Ethernet adapter (RTL8156) keeps dropping off USB with link power management on
    kernelParams = [ "usbcore.quirks=0bda:8156:k" ];
  };

  # No hardware.graphics: the kernel driver gives Jellyfin /dev/dri, and its image brings the drivers
  hardware.cpu.intel.updateMicrocode = true;
  services.hardware.bolt.enable = true;
}
