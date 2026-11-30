include $(TOPDIR)/rules.mk

PKG_NAME:=mr47be-die-switch
PKG_RELEASE:=27
PKG_FLAGS:=nonshared

include $(INCLUDE_DIR)/package.mk

define Package/mr47be-die-switch
  SECTION:=net
  CATEGORY:=Network
  TITLE:=Mercusys MR47BE V2 QCA8084 die switch-mode uplink (LAN2/LAN3)
  DEPENDS:=@TARGET_qualcommbe +kmod-dsa-qca8386 +mdio-tools
endef

define Build/Compile
endef

# Runtime flags are shipped disabled; enable with:
#   touch /etc/mr47be-die.flip-enabled   (flip gate)
#   touch /etc/mr47be-die.dsa            (DSA path, experimental)
define Package/mr47be-die-switch/install
	$(INSTALL_DIR) $(1)/usr/sbin $(1)/etc $(1)/etc/init.d $(1)/etc/hotplug.d/net $(1)/etc/hotplug.d/iface
	$(INSTALL_BIN) ./files/mr47be-die-switch $(1)/usr/sbin/
	$(INSTALL_BIN) ./files/mr47be-die-switch.init $(1)/etc/init.d/mr47be-die-switch
	$(INSTALL_BIN) ./files/wan-rename.init $(1)/etc/init.d/wan-rename
	$(INSTALL_BIN) ./files/mr47be-polish.init $(1)/etc/init.d/mr47be-polish
	$(INSTALL_BIN) ./files/30-mr47be-die-switch $(1)/etc/hotplug.d/net/
	$(INSTALL_BIN) ./files/40-mr47be-die-watch $(1)/etc/hotplug.d/iface/
	# v32: WORK_MODE flip'i ACIK (REF/v27 ile ayni) -> die LAN1/2/3 tarafine
	# gecirir. DSA yolu (/etc/mr47be-die.dsa) KAPALI: v31'de DSA yolu acikken
	# script WAN'i gmac1'den DSA 'wan' portuna tasiyor, ama o port hic acilmiyor
	# -> WAN ve DHCP olmuyordu. v27'de (calisan) bu bayrak kurulu degildi.
	$(INSTALL_DATA) ./files/mr47be-die.flip-enabled $(1)/etc/
	# Deneysel: touch /etc/mr47be-die.dsa  (DSA yolu - cihazda dogrulanmadi)
endef

$(eval $(call BuildPackage,mr47be-die-switch))
