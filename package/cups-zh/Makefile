include $(TOPDIR)/rules.mk
include $(INCLUDE_DIR)/package.mk

PKG_NAME:=cups-zh
PKG_RELEASE:=1

define Package/cups-zh
  SECTION:=utils
  CATEGORY:=Utilities
  TITLE:=CUPS Chinese Translation
  DEPENDS:=+cups
endef

define Package/cups-zh/description
  CUPS Web interface Chinese localization (overwrite templates)
endef

define Build/Compile
endef

define Package/cups-zh/install
	$(INSTALL_DIR) $(1)/usr/share/cups/templates
	$(CP) ./files/templates/* $(1)/usr/share/cups/templates/ 2>/dev/null || true
	$(INSTALL_DIR) $(1)/usr/share/cups/templates/default.en
	$(CP) $(1)/usr/share/cups/templates/*.tmpl $(1)/usr/share/cups/templates/default.en/ 2>/dev/null || true
endef

$(eval $(call BuildPackage,cups-zh))
