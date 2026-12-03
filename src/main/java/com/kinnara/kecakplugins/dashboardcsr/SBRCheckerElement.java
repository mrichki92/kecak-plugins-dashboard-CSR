package com.kinnara.kecakplugins.dashboardcsr;

import org.joget.apps.app.service.AppUtil;
import org.joget.apps.form.model.Element;
import org.joget.apps.form.model.FormBuilderPaletteElement;
import org.joget.apps.form.model.FormBuilderPalette;
import org.joget.apps.form.model.FormData;
import org.joget.plugin.base.PluginManager;

import java.util.Map;

public class SBRCheckerElement extends Element implements FormBuilderPaletteElement {

    @Override
    public String getName() {
        return "SBR Instant NIK Checker";
    }

    @Override
    public String getVersion() {
        return "1.0.0";
    }

    @Override
    public String getDescription() {
        return "Tombol Cek SBR via JSON API dl_mst_sbr untuk validasi status NIK.";
    }

    @Override
    public String getLabel() {
        return getName();
    }

    @Override
    public String getClassName() {
        return getClass().getName();
    }

    @Override
    public String renderTemplate(FormData formData, Map dataModel) {
        String template = "SBRCheckerElement.ftl";

        // Ambil konfigurasi dari Form Builder Properties (opsional/default)
        String nikFieldId = getPropertyString("nikFieldId").isEmpty() ? "nik" : getPropertyString("nikFieldId");
        String datalistId = getPropertyString("datalistId").isEmpty() ? "dl_mst_sbr" : getPropertyString("datalistId");
        String appId = AppUtil.getCurrentAppDefinition().getAppId();

        dataModel.put("element", this);
        dataModel.put("nikFieldId", nikFieldId);
        dataModel.put("datalistId", datalistId);
        dataModel.put("appId", appId);
        dataModel.put("contextPath", AppUtil.getRequestContextPath());

        PluginManager pluginManager = (PluginManager) AppUtil.getApplicationContext().getBean("pluginManager");
        return pluginManager.getPluginFreeMarkerTemplate(dataModel, getClassName(), "/templates/" + template, "/messages/SBRCheckerElement");
    }

    @Override
    public String getPropertyOptions() {
        return AppUtil.readPluginResource(getClassName(), "/properties/SBRCheckerElement.json", null, true, "/messages/SBRCheckerElement");
    }

    @Override
    public String getFormBuilderCategory() {
        return FormBuilderPalette.CATEGORY_CUSTOM;
    }

    @Override
    public int getFormBuilderPosition() {
        return 500;
    }

    @Override
    public String getFormBuilderIcon() {
        return "/plugin/org.joget.apps.form.lib.TextField/images/textField_icon.gif";
    }

    @Override
    public String getFormBuilderTemplate() {
        return "<div class='form-cell'><label class='label'>SBR Instant NIK Checker</label><button type='button' class='btn'>Cek SBR</button></div>";
    }
}