package com.kinnara.kecakplugins.dashboardcsr;

import org.joget.apps.app.model.AppDefinition;
import org.joget.apps.app.service.AppUtil;
import org.joget.apps.userview.model.UserviewMenu;
import org.joget.plugin.base.PluginManager;
import org.springframework.context.ApplicationContext;

import java.util.HashMap;
import java.util.Map;

public class ExecutiveKPIScorecardMenu extends UserviewMenu {

    @Override
    public String getCategory() {
        return "Kecak";
    }

    @Override
    public String getIcon() {
        return "/plugin/org.joget.apps.userview.lib.RunProcess/images/grid_icon.gif";
    }

    @Override
    public String getRenderPage() {
        Map<String, Object> dataModel = new HashMap<>();
        AppDefinition appDefinition = AppUtil.getCurrentAppDefinition();

        dataModel.put("className", getClassName());
        dataModel.put("assetVersion", getVersion());
        dataModel.put("appId", appDefinition != null ? appDefinition.getAppId() : "");
        dataModel.put("appVersion", appDefinition != null && appDefinition.getVersion() != null
                ? appDefinition.getVersion().toString() : "1");

        // Konfigurasi ID Datalist default (bisa diubah lewat Properties jika perlu)
        dataModel.put("dlProposal", getPropertyOrDefault("dlProposal", "dl_proposal_masuk"));
        dataModel.put("dlFlagship", getPropertyOrDefault("dlFlagship", "dl_flagship_kinerja"));
        dataModel.put("dlPumk", getPropertyOrDefault("dlPumk", "dl_pumk_portofolio"));
        dataModel.put("dlLaporan", getPropertyOrDefault("dlLaporan", "dl_laporan_lapangan"));

        ApplicationContext context = AppUtil.getApplicationContext();
        PluginManager pluginManager = (PluginManager) context.getBean("pluginManager");
        return pluginManager.getPluginFreeMarkerTemplate(
                dataModel, getClassName(), "/templates/ExecutiveKPIScorecard.ftl", null);
    }

    private String getPropertyOrDefault(String key, String defaultValue) {
        String val = getPropertyString(key);
        return (val == null || val.trim().isEmpty()) ? defaultValue : val.trim();
    }

    @Override
    public String getName() {
        return "Executive KPI Scorecard";
    }

    @Override
    public String getVersion() {
        return "1.0.0";
    }

    @Override
    public String getDescription() {
        return "4 kartu ringkasan KPI CSR (Proposal Approved, Rata-rata SROI, Portofolio PUMK, NPL PUMK).";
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
    public String getPropertyOptions() {
        return "[{\"title\":\"Konfigurasi Executive KPI Scorecard (plg_kpi_scorecard)\",\"properties\":["
                + "{\"name\":\"dlProposal\",\"label\":\"Datalist Proposal Masuk\",\"type\":\"textfield\",\"value\":\"dl_proposal_masuk\"},"
                + "{\"name\":\"dlFlagship\",\"label\":\"Datalist Monitoring SROI\",\"type\":\"textfield\",\"value\":\"dl_flagship_kinerja\"},"
                + "{\"name\":\"dlPumk\",\"label\":\"Datalist Portofolio PUMK\",\"type\":\"textfield\",\"value\":\"dl_pumk_portofolio\"},"
                + "{\"name\":\"dlLaporan\",\"label\":\"Datalist Laporan Lapangan\",\"type\":\"textfield\",\"value\":\"dl_laporan_lapangan\"}"
                + "]}]";
    }

    @Override
    public boolean isHomePageSupported() {
        return true;
    }

    @Override
    public String getDecoratedMenu() {
        return null;
    }
}