package com.kinnara.kecakplugins.dashboardcsr;

import org.joget.apps.app.model.AppDefinition;
import org.joget.apps.app.model.DatalistDefinition;
import org.joget.apps.app.model.FormDefinition;
import org.joget.apps.app.service.AppUtil;
import org.joget.apps.datalist.model.DataList;
import org.joget.apps.datalist.model.DataListColumn;
import org.joget.apps.datalist.service.DataListService;
import org.joget.apps.form.model.Element;
import org.joget.apps.form.model.Form;
import org.joget.apps.form.service.FormService;
import org.joget.apps.userview.model.UserviewMenu;
import org.joget.commons.util.LogUtil;
import org.joget.plugin.base.PluginManager;
import org.joget.plugin.base.PluginWebSupport;
import org.json.JSONArray;
import org.json.JSONException;
import org.json.JSONObject;
import org.springframework.context.ApplicationContext;
import org.springframework.dao.DataAccessException;
import org.springframework.jdbc.core.JdbcTemplate;

import javax.servlet.ServletException;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.sql.DataSource;
import java.io.IOException;
import java.util.ArrayList;
import java.util.Collection;
import java.util.HashMap;
import java.util.List;
import java.util.Map;
import java.util.regex.Pattern;

public class CSRMapUserviewMenu extends UserviewMenu implements PluginWebSupport {
    private static final String GEOLOCATION_CLASS =
            "com.kinnara.kecakplugins.geolocation.GeolocationElement";
    private static final Pattern IDENTIFIER_PATTERN = Pattern.compile("[A-Za-z0-9_]+");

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

        // === DIPINDAHKAN KE ATAS BLOK TRY: Tetap terkirim ke .ftl walau query peta gagal ===
        dataModel.put("className", getClassName());
        dataModel.put("assetVersion", getVersion());
        AppDefinition appDefinition = AppUtil.getCurrentAppDefinition();
        dataModel.put("appId", appDefinition != null ? appDefinition.getAppId() : "");
        dataModel.put("appVersion", appDefinition != null && appDefinition.getVersion() != null
                ? appDefinition.getVersion().toString() : "1");
        // ==================================================================================

        String formId = getPropertyString("formId");
        String fieldId = getPropertyString("geolocationField");
        String datalistId = getPropertyString("auditDatalistId");
        dataModel.put("auditDatalistId", datalistId == null ? "" : datalistId);
        dataModel.put("auditDatalistColumns", new ArrayList<Map<String, String>>());
        if (datalistId != null && !datalistId.trim().isEmpty()) {
            try {
                dataModel.put("auditDatalistColumns",
                        getVisibleDatalistColumns(appDefinition, datalistId.trim()));
            } catch (IllegalArgumentException e) {
                dataModel.put("auditDatalistError", e.getMessage());
            } catch (RuntimeException e) {
                LogUtil.error(getClassName(), e, "Unable to load the selected datalist configuration.");
                dataModel.put("auditDatalistError", "Unable to load the selected datalist configuration.");
            }
        }
        try {
            if (formId == null || formId.trim().isEmpty()
                    || fieldId == null || fieldId.trim().isEmpty()) {
                throw new IllegalArgumentException("Select a form and Geolocation field in the menu settings.");
            }

            FormDefinition formDefinition = findFormDefinition(appDefinition, formId);
            if (formDefinition == null) {
                throw new IllegalArgumentException("The selected form is not available in the current app.");
            }
            Form form = createForm(formDefinition);
            if (!containsGeolocationField(form, fieldId)) {
                throw new IllegalArgumentException("The selected field is not a Geolocation field in that form.");
            }

            String tableName = "app_fd_" + getFormTableName(formDefinition);
            String columnName = "c_" + fieldId;
            validateIdentifier(tableName, "form table");
            validateIdentifier(columnName, "Geolocation column");

            ApplicationContext context = AppUtil.getApplicationContext();
            DataSource dataSource = (DataSource) context.getBean("setupDataSource");
            List<String> storedLocations = new JdbcTemplate(dataSource).query(
                    "SELECT " + columnName + " FROM " + tableName
                            + " WHERE " + columnName + " IS NOT NULL AND " + columnName + " <> ''",
                    (resultSet, rowNumber) -> resultSet.getString(1)
            );

            List<Map<String,String>> locations = parseLocations(storedLocations);
            dataModel.put("locations", locations);
            dataModel.put("locationCount", locations.size());

            PluginManager pluginManager = (PluginManager) context.getBean("pluginManager");
            return pluginManager.getPluginFreeMarkerTemplate(
                    dataModel, getClassName(), "/templates/CSRMapUserviewMenu.ftl",
                    "/messages/CSRMapUserviewMenu");
        } catch (IllegalArgumentException e) {
            dataModel.put("errorMessage", e.getMessage());
        } catch (DataAccessException e) {
            LogUtil.error(getClassName(), e, "Unable to load geolocation records for the CSR map.");
            dataModel.put("errorMessage", "Unable to load map locations. Check the selected form and field configuration.");
        } catch (JSONException e) {
            LogUtil.error(getClassName(), e, "Unable to read stored Geolocation JSON.");
            dataModel.put("errorMessage", "Some stored location data could not be read.");
        }

        ApplicationContext context = AppUtil.getApplicationContext();
        PluginManager pluginManager = (PluginManager) context.getBean("pluginManager");
        return pluginManager.getPluginFreeMarkerTemplate(
                dataModel, getClassName(), "/templates/CSRMapUserviewMenu.ftl",
                "/messages/CSRMapUserviewMenu");
    }

    private List<Map<String, String>> parseLocations(List<String> storedLocations) throws JSONException {
        List<Map<String, String>> locations = new ArrayList<>();
        int malformedCount = 0;
        for (String storedLocation : storedLocations) {
            try {
                JSONObject value = new JSONObject(storedLocation);
                double latitude = Double.parseDouble(value.optString("latitude", ""));
                double longitude = Double.parseDouble(value.optString("longitude", ""));
                if (!isValidPoint(latitude, longitude)) {
                    malformedCount++;
                    continue;
                }

                Map<String, String> location = new HashMap<>();
                location.put("latitude", Double.toString(latitude));
                location.put("longitude", Double.toString(longitude));
                location.put("address", value.optString("address", "").trim());
                location.put("detail", value.optString("detail", "").trim());
                locations.add(location);
            } catch (JSONException | NumberFormatException e) {
                malformedCount++;
            }
        }

        if (malformedCount > 0) {
            LogUtil.warn(getClassName(), malformedCount + " malformed Geolocation value(s) were skipped.");
        }
        return locations;
    }

    private boolean isValidPoint(double latitude, double longitude) {
        return !Double.isNaN(latitude) && !Double.isInfinite(latitude)
                && !Double.isNaN(longitude) && !Double.isInfinite(longitude)
                && latitude >= -90 && latitude <= 90
                && longitude >= -180 && longitude <= 180;
    }

    private FormDefinition findFormDefinition(AppDefinition appDefinition, String formId) {
        if (appDefinition == null || appDefinition.getFormDefinitionList() == null) {
            return null;
        }
        for (FormDefinition formDefinition : appDefinition.getFormDefinitionList()) {
            if (formId.equals(formDefinition.getId())) {
                return formDefinition;
            }
        }
        return null;
    }

    private Form createForm(FormDefinition formDefinition) {
        if (formDefinition.getJson() == null || formDefinition.getJson().trim().isEmpty()) {
            throw new IllegalArgumentException("The selected form has no saved definition.");
        }
        FormService formService = (FormService) AppUtil.getApplicationContext().getBean("formService");
        return (Form) formService.createElementFromJson(formDefinition.getJson(), false);
    }

    private boolean containsGeolocationField(Element element, String fieldId) {
        if (element == null) {
            return false;
        }
        if (GEOLOCATION_CLASS.equals(element.getClassName())
                && fieldId.equals(element.getPropertyString("id"))) {
            return true;
        }
        Collection<Element> children = element.getChildren();
        if (children != null) {
            for (Element child : children) {
                if (containsGeolocationField(child, fieldId)) {
                    return true;
                }
            }
        }
        return false;
    }

    private String getFormTableName(FormDefinition formDefinition) {
        String tableName = formDefinition.getTableName();
        return tableName == null || tableName.trim().isEmpty()
                ? formDefinition.getId()
                : tableName.trim();
    }

    private void validateIdentifier(String identifier, String label) {
        if (identifier == null || !IDENTIFIER_PATTERN.matcher(identifier).matches()) {
            throw new IllegalArgumentException("Invalid " + label + " configuration.");
        }
    }

    @Override
    public void webService(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        String action = request.getParameter("action");
        if ("getDatalistOptions".equals(action)) {
            try {
                writeDatalistOptions(response);
            } catch (JSONException e) {
                LogUtil.error(getClassName(), e, "Unable to return datalist options.");
                response.sendError(HttpServletResponse.SC_INTERNAL_SERVER_ERROR);
            }
            return;
        }
        if (!"getGeolocationFields".equals(action)) {
            response.sendError(HttpServletResponse.SC_NO_CONTENT);
            return;
        }

        AppDefinition appDefinition = AppUtil.getCurrentAppDefinition();
        FormDefinition formDefinition = findFormDefinition(
                appDefinition, request.getParameter("formId"));
        JSONArray options = new JSONArray();
        options.put(option("", ""));

        try {
            if (formDefinition != null) {
                addGeolocationFieldOptions(createForm(formDefinition), options);
            }
            response.setContentType("application/json");
            response.setCharacterEncoding("UTF-8");
            options.write(response.getWriter());
        } catch (IllegalArgumentException e) {
            response.sendError(HttpServletResponse.SC_BAD_REQUEST, e.getMessage());
        } catch (JSONException e) {
            LogUtil.error(getClassName(), e, "Unable to return Geolocation field options.");
            response.sendError(HttpServletResponse.SC_INTERNAL_SERVER_ERROR);
        }
    }

    private void writeDatalistOptions(HttpServletResponse response) throws IOException, JSONException {
        AppDefinition appDefinition = AppUtil.getCurrentAppDefinition();
        JSONArray options = new JSONArray();
        options.put(option("", ""));
        if (appDefinition != null && appDefinition.getDatalistDefinitionList() != null) {
            for (DatalistDefinition definition : appDefinition.getDatalistDefinitionList()) {
                if (definition == null || definition.getId() == null) {
                    continue;
                }
                String name = definition.getName();
                String label = name == null || name.trim().isEmpty()
                        ? definition.getId()
                        : name + " (" + definition.getId() + ")";
                options.put(option(definition.getId(), label));
            }
        }
        response.setContentType("application/json");
        response.setCharacterEncoding("UTF-8");
        options.write(response.getWriter());
    }

    private List<Map<String, String>> getVisibleDatalistColumns(
            AppDefinition appDefinition, String datalistId) {
        if (appDefinition == null || appDefinition.getDatalistDefinitionList() == null) {
            throw new IllegalArgumentException("The selected datalist is not available in the current app.");
        }
        DatalistDefinition definition = null;
        for (DatalistDefinition candidate : appDefinition.getDatalistDefinitionList()) {
            if (candidate != null && datalistId.equals(candidate.getId())) {
                definition = candidate;
                break;
            }
        }
        if (definition == null || definition.getJson() == null || definition.getJson().trim().isEmpty()) {
            throw new IllegalArgumentException("The selected datalist has no saved definition.");
        }

        DataListService dataListService =
                (DataListService) AppUtil.getApplicationContext().getBean("dataListService");
        DataList dataList = dataListService.fromJson(definition.getJson());
        if (dataList == null || dataList.getColumns() == null) {
            throw new IllegalArgumentException("The selected datalist has no configured columns.");
        }

        List<Map<String, String>> columns = new ArrayList<>();
        for (DataListColumn column : dataList.getColumns()) {
            if (column == null || column.isHidden() || !column.isPermitted()
                    || column.getName() == null || column.getName().trim().isEmpty()) {
                continue;
            }
            Map<String, String> item = new HashMap<>();
            item.put("name", column.getName());
            item.put("label", column.getLabel() == null ? column.getName() : column.getLabel());
            columns.add(item);
        }
        if (columns.isEmpty()) {
            throw new IllegalArgumentException("The selected datalist has no visible columns.");
        }
        return columns;
    }

    private void addGeolocationFieldOptions(Element element, JSONArray options) throws JSONException {
        if (element == null) {
            return;
        }
        if (GEOLOCATION_CLASS.equals(element.getClassName())) {
            String fieldId = element.getPropertyString("id");
            if (fieldId != null && !fieldId.trim().isEmpty()) {
                options.put(option(fieldId, element.getPropertyString("label") + " (" + fieldId + ")"));
            }
        }
        Collection<Element> children = element.getChildren();
        if (children != null) {
            for (Element child : children) {
                addGeolocationFieldOptions(child, options);
            }
        }
    }

    private Map<String, String> option(String value, String label) {
        Map<String, String> option = new HashMap<>();
        option.put("value", value);
        option.put("label", label);
        return option;
    }

    @Override
    public String getName() {
        return "Dashboard CSR";
    }

    @Override
    public String getVersion() {
        return "1.0.1";
    }

    @Override
    public String getDescription() {
        return "Displays saved Geolocation form records as pins on a map.";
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
        Object[] arguments = new Object[]{getClassName()};
        return AppUtil.readPluginResource(
                getClassName(), "/properties/CSRMapUserviewMenu.json",
                arguments, false, "/messages/CSRMapUserviewMenu");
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