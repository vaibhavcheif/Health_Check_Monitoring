# System Health Check Script

## Overview
This is a **menu-based Bash script** that performs essential **system health checks** and sends a **comprehensive report via email** every four hours. It helps in monitoring disk usage, running services, memory usage, and CPU performance.

## Features
- **Check Disk Usage**: Displays available and used disk space.
- **Monitor Running Services**: Lists currently active services.
- **Assess Memory Usage**: Shows memory consumption.
- **Evaluate CPU Usage**: Monitors CPU performance.
- **Send Comprehensive Report via Email**: Gathers system data and sends a detailed report.
- **Automated Email Report Every Four Hours** (via `cron`).

## Prerequisites
Ensure your system meets the following requirements:
- **Linux (Ubuntu, CentOS, or any Unix-based system)**
- **Bash Shell**
- **mailx (for email functionality)**
- **sudo access**

Step 1: Install Postfix and Mail Utilities
```sh
sudo apt update
sudo apt install postfix mailutils -y

```
Step 2: Edit Postfix Configuration
```sh
sudo nano /etc/postfix/main.cf

Add/modify the following settings:

# Relay through Gmail
relayhost = [smtp.gmail.com]:587

# Gmail authentication
smtp_sasl_auth_enable = yes
smtp_sasl_password_maps = hash:/etc/postfix/sasl_passwd
smtp_sasl_security_options = noanonymous
smtp_sasl_mechanism_filter = plain, login

# TLS configuration
smtp_tls_security_level = encrypt
smtp_tls_CAfile = /etc/ssl/certs/ca-certificates.crt
smtp_tls_session_cache_database = btree:${data_directory}/smtp_scache

# General settings
myhostname = ip-172-31-3-99
myorigin = /etc/mailname
mydestination = localhost

Note: Make sure smtp_tls_security_level = encrypt has no extra spaces or comments on the same line.

Step 3: Set Gmail Credentials for Postfix

sudo nano /etc/postfix/sasl_passwd

Add your Gmail credentials:

[smtp.gmail.com]:587 your_email@gmail.com:your_app_password

Important: Use an App Password if using 2FA with Gmail.
Do not use your normal Gmail password.

Secure the file:

sudo chmod 600 /etc/postfix/sasl_passwd
sudo postmap /etc/postfix/sasl_passwd

Step 4: Restart Postfix


sudo systemctl restart postfix
sudo systemctl enable postfix

Step 5: Test Email Sending

Send a test email from the command line:

echo "This is a test email from Postfix" | mail -s "Test Email" your_email@gmail.com

Check the mail queue:

mailq

Step 6: Troubleshooting Common Issues

| Issue                         | Cause                        | Solution                                                      |
| ----------------------------- | ---------------------------- | ------------------------------------------------------------- |
| `Invalid TLS level "encrypt"` | Typo or comment on same line | Ensure `smtp_tls_security_level = encrypt` is on its own line |
| `Network is unreachable`      | IPv6 connectivity issue      | Disable IPv6 in Postfix or use IPv4 address for Gmail         |
| Emails stuck in queue         | Authentication failure       | Verify `sasl_passwd` file and app password                    |

Step 7: Verify Successful Delivery
Check /var/log/mail.log:

sudo tail -f /var/log/mail.log
Look for:

Trusted TLS connection established to smtp.gmail.com
status=sent (250 2.0.0 OK)


## Installation
1. Clone this repository:
```sh
git clone https://github.com/vaibhavcheif/Health_Check_Monitoring.git
cd Menu-Based-Health-Check-System
```

2. Make the script executable:
```sh
chmod +x menu.sh
```

3. Set up your email for receiving reports (modify `EMAIL` in the script):
```sh
EMAIL="your-email@example.com"
```

## Usage
Run the script using:
```sh
./system_health.sh
```
A menu will appear:
```
=============================
 System Health Check Menu
=============================
1. Check Disk Usage
2. Monitor Running Services
3. Assess Memory Usage
4. Evaluate CPU Usage
5. Send Comprehensive Report
6. Exit
Enter your choice:
```
Select an option and follow the on-screen instructions.

## Automating the Report
To send the system health report every **four hours**, add a `cron` job:
```sh
crontab -e
```
Add the following line at the end:
```
0 */4 * * * /path/to/system_health.sh --email
```
Save and exit.

## Logging
- Logs are stored in `/var/log/sys_health.log`
- You can check logs using:
```sh
tail -f /var/log/sys_health.log
```


