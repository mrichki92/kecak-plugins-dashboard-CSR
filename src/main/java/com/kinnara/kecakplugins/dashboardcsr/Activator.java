package com.kinnara.kecakplugins.dashboardcsr;

import org.osgi.framework.BundleActivator;
import org.osgi.framework.BundleContext;
import org.osgi.framework.ServiceRegistration;

import java.util.ArrayList;
import java.util.List;

public class Activator implements BundleActivator {
    private List<ServiceRegistration<?>> registrationList;

    @Override
    public void start(BundleContext context) {
        registrationList = new ArrayList<>();

        // 1. Daftarkan Menu Dashboard CSR Map
        registrationList.add(context.registerService(
                CSRMapUserviewMenu.class.getName(),
                new CSRMapUserviewMenu(),
                null
        ));

        // 2. Daftarkan Form Element SBR Instant NIK Checker
        registrationList.add(context.registerService(
                SBRCheckerElement.class.getName(),
                new SBRCheckerElement(),
                null
        ));

        registrationList.add(context.registerService(
            ExecutiveKPIScorecardMenu.class.getName(),
            new ExecutiveKPIScorecardMenu(),
            null
        ));
    }

    @Override
    public void stop(BundleContext context) {
        if (registrationList != null) {
            for (ServiceRegistration<?> registration : registrationList) {
                if (registration != null) {
                    registration.unregister();
                }
            }
        }
    }
}