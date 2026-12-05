# Referencias técnicas (APA 7)

Microsoft. (s. f.). *INetFwPolicy2::get_FirewallEnabled method (netfw.h).* Microsoft Learn.
https://learn.microsoft.com/en-us/windows/win32/api/netfw/nf-netfw-inetfwpolicy2-get_firewallenabled

Microsoft. (s. f.). *MSFT_MpComputerStatus class.* Microsoft Learn.
https://learn.microsoft.com/en-us/previous-versions/windows/desktop/defender/msft-mpcomputerstatus

Microsoft. (s. f.). *User Account Control settings and configuration.* Microsoft Learn.
https://learn.microsoft.com/en-us/windows/security/application-security/application-control/user-account-control/settings-and-configuration

Microsoft. (s. f.). *TOKEN_ELEVATION structure (winnt.h).* Microsoft Learn.
https://learn.microsoft.com/en-us/windows/win32/api/winnt/ns-winnt-token_elevation

La implementación consulta FirewallEnabled por perfil, AntivirusEnabled y
RealTimeProtectionEnabled en WMI, y parámetros documentados de UAC. La elevación
corresponde exclusivamente al proceso actual. Estas señales tienen un alcance limitado;
no constituyen una certificación global del estado de seguridad.
