package com.kinnara.kecakplugins.dashboardcsr;

import org.joget.apps.app.model.AppDefinition;
import org.joget.apps.app.service.AppUtil;
import org.joget.apps.form.model.Element;
import org.joget.apps.form.model.Form;
import org.joget.apps.form.model.FormBuilderPaletteElement;
import org.joget.apps.form.model.FormData;
import org.joget.apps.form.service.FormUtil;
import org.joget.commons.util.LogUtil;
import org.joget.plugin.base.PluginManager;
import org.springframework.context.ApplicationContext;
import org.springframework.jdbc.core.JdbcTemplate;

import javax.sql.DataSource;
import java.util.List;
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
        return "Validasi instan NIK/NIB terhadap database Single Beneficiary Registry (SBR) dan mencegah duplikasi.";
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
        return AppUtil.readPluginResource(
                getClassName(), "/properties/SBRCheckerElement.json",
                null, false, "/messages/SBRCheckerElement");
    }

    @Override
    public String getFormBuilderCategory() {
        return "Custom";
    }

    @Override
    public int getFormBuilderPosition() {
        return 100;
    }

    @Override
    public String getFormBuilderIcon() {
        return "/plugin/org.joget.apps.form.lib.TextField/images/textField_icon.gif";
    }

    @Override
    public String getFormBuilderTemplate() {
        return "<label class='label'>SBR Instant NIK Checker</label><button type='button'>Cek SBR Instan</button>";
    }

    @Override
    public String renderTemplate(FormData formData, Map dataModel) {
        String template = "SBRCheckerElement.ftl";
        AppDefinition appDef = AppUtil.getCurrentAppDefinition();

        String nikFieldId = getPropertyString("nikFieldId");
        if (nikFieldId == null || nikFieldId.trim().isEmpty()) {
            nikFieldId = "nik_pemohon";
        }

        String datalistId = getPropertyString("datalistId");
        if (datalistId == null || datalistId.trim().isEmpty()) {
            datalistId = "dl_mst_sbr";
        }

        dataModel.put("nikFieldId", nikFieldId);
        dataModel.put("datalistId", datalistId);
        dataModel.put("appId", appDef != null ? appDef.getAppId() : "");
        dataModel.put("appVersion", appDef != null && appDef.getVersion() != null ? appDef.getVersion().toString() : "1");
        dataModel.put("contextPath", AppUtil.getRequestContextPath());

        PluginManager pluginManager = (PluginManager) AppUtil.getApplicationContext().getBean("pluginManager");
        return pluginManager.getPluginFreeMarkerTemplate(dataModel, getClassName(), "/templates/" + template, null);
    }

    @Override
    public Boolean selfValidate(FormData formData) {
        String id = FormUtil.getElementParameterName(this);
        String nikFieldId = getPropertyString("nikFieldId");
        if (nikFieldId == null || nikFieldId.trim().isEmpty()) {
            nikFieldId = "nik_pemohon";
        }

        // Ambil nilai NIK dengan aman (mendukung parameter dengan maupun tanpa prefix form)
        String nikValue = null;
        Form rootForm = FormUtil.findRootForm(this);
        if (rootForm != null) {
            Element nikElement = FormUtil.findElement(nikFieldId, rootForm, formData);
            if (nikElement != null) {
                nikValue = FormUtil.getElementPropertyValue(nikElement, formData);
            }
        }
        if (nikValue == null || nikValue.trim().isEmpty()) {
            nikValue = formData.getRequestParameter(nikFieldId);
        }
        if (nikValue == null || nikValue.trim().isEmpty()) {
            return true;
        }

        nikValue = nikValue.trim();

        try {
            ApplicationContext context = AppUtil.getApplicationContext();
            DataSource dataSource = (DataSource) context.getBean("setupDataSource");
            JdbcTemplate jdbc = new JdbcTemplate(dataSource);

            // 1. Cek ke Master SBR (app_fd_mst_sbr)
            List<Map<String, Object>> sbrRows = jdbc.queryForList(
                    "SELECT * FROM app_fd_mst_sbr WHERE TRIM(c_nik_nib) = ?",
                    nikValue
            );

            for (Map<String, Object> row : sbrRows) {
                String blacklist = getCol(row, "c_status_blacklist", "Aktif");
                String nama = getCol(row, "c_nama_penerima", "");
                String rawBantuan = getCol(row, "c_jumlah_bantuan_diterima", "");
                if (rawBantuan.isEmpty()) {
                    rawBantuan = getCol(row, "c_riwayat_bantuan", "0");
                }

                boolean isBlacklist = "blacklist".equalsIgnoreCase(blacklist.trim());
                boolean isPernahTerima = false;
                String riwayatLabel = "Belum Pernah";

                String digitsOnly = rawBantuan.replaceAll("[^0-9.]", "");
                if (!digitsOnly.isEmpty()) {
                    double jmlBantuan = Double.parseDouble(digitsOnly);
                    if (jmlBantuan > 0) {
                        isPernahTerima = true;
                        riwayatLabel = "Pernah Menerima (" + (int) jmlBantuan + "x)";
                    }
                } else {
                    String teksLama = rawBantuan.trim();
                    isPernahTerima = teksLama.toLowerCase().contains("pernah menerima");
                    riwayatLabel = teksLama.isEmpty() ? "Belum Pernah" : teksLama;
                }

                if (isBlacklist || isPernahTerima) {
                    StringBuilder alasan = new StringBuilder();
                    if (isBlacklist) alasan.append("Status SBR: BLACKLIST");
                    if (isPernahTerima) {
                        if (alasan.length() > 0) alasan.append(" | ");
                        alasan.append("Riwayat Bantuan: ").append(riwayatLabel);
                    }
                    formData.addFormError(id, "GUGUR / DUPLIKASI SBR! Pemohon " + nama + " (" + nikValue + ") terdeteksi bermasalah (" + alasan + ").");
                    return false;
                }
            }

            // 2. Cek duplikasi pengajuan pada tabel pengajuan proposal saat ini (app_fd_frm_proposal_intake)
            String currentRecordId = formData.getPrimaryKeyValue();
            Integer existingCount;
            if (currentRecordId != null && !currentRecordId.isEmpty()) {
                existingCount = jdbc.queryForObject(
                        "SELECT COUNT(*) FROM app_fd_frm_proposal_intake WHERE TRIM(c_nik_pemohon) = ? AND id <> ?",
                        Integer.class, nikValue, currentRecordId
                );
            } else {
                existingCount = jdbc.queryForObject(
                        "SELECT COUNT(*) FROM app_fd_frm_proposal_intake WHERE TRIM(c_nik_pemohon) = ?",
                        Integer.class, nikValue
                );
            }

            if (existingCount != null && existingCount > 0) {
                formData.addFormError(id, "DUPLIKASI PENGAJUAN! NIK/NIB " + nikValue + " sudah tercatat (" + existingCount + "x) di sistem.");
                return false;
            }

        } catch (Exception e) {
            LogUtil.error(getClassName(), e, "Gagal melakukan validasi server-side SBR untuk NIK: " + nikValue);
        }

        return true;
    }

    private String getCol(Map<String, Object> row, String key, String defaultVal) {
        Object val = row.get(key);
        if (val == null) {
            for (Map.Entry<String, Object> entry : row.entrySet()) {
                if (entry.getKey() != null && entry.getKey().equalsIgnoreCase(key)) {
                    val = entry.getValue();
                    break;
                }
            }
        }
        return (val != null && !String.valueOf(val).trim().isEmpty()) ? String.valueOf(val).trim() : defaultVal;
    }
}