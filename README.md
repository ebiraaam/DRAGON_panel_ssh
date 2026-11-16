# DRAGON Panel SSH

![DRAGON Panel SSH management banner](assets/dragon-panel-banner.png)

پنل مدیریت کاربران SSH برای Ubuntu/Debian با امکانات ساخت کاربر، تاریخ انقضا، محدودیت اتصال هم‌زمان و سهمیه ترافیک.

> این نسخه برای استفاده مدیریتی روی سرورهایی است که مالک یا مدیر مجاز آن‌ها هستید. قوانین اپراتور، ارائه‌دهنده VPS و قوانین محلی را رعایت کنید.

## امکانات

- ساخت، حذف و ویرایش کاربران SSH
- تعیین رمز عبور و تاریخ انقضا
- محدودیت اتصال هم‌زمان
- سهمیه ترافیک بر اساس GB؛ مقدار `0` یعنی نامحدود
- ثبت مصرف TX و RX قابل انتساب به اتصال‌های tunnel
- قفل‌کردن کاربر و قطع نشست‌ها پس از اتمام سهمیه
- نمایش مصرف و سهمیه در گزارش کاربران
- پشتیبانی از سرویس‌ها و ماژول‌های موجود پروژه مانند OpenVPN، Squid، Dropbear و BadVPN

## نصب سریع روی Ubuntu

دستور زیر را با دسترسی root اجرا کنید:

```bash
curl -fsSL https://raw.githubusercontent.com/ebiraaam/DRAGON_panel_ssh/main/hehe -o /tmp/dragon-installer
chmod 700 /tmp/dragon-installer
/tmp/dragon-installer
```

اگر `curl` نصب نیست:

```bash
apt-get update -y && apt-get install -y curl
```

## نصب از سورس

```bash
git clone https://github.com/ebiraaam/DRAGON_panel_ssh.git
cd DRAGON_panel_ssh
chmod +x hehe
./hehe
```

نصب‌کننده ماژول `trafficquota` را در مسیر `/bin/trafficquota` قرار می‌دهد و فایل‌های زیر را ایجاد می‌کند:

```text
/etc/VPSManager/traffic.db
/etc/VPSManager/traffic/
```

## سهمیه حجم

در منوی ساخت کاربر SSH، بعد از محدودیت اتصال، مقدار زیر پرسیده می‌شود:

```text
Traffic quota in GB (0 = unlimited):
```

برای مشاهده وضعیت مصرف:

```bash
/bin/trafficquota --report
infousers
```

برای بررسی دستی:

```bash
/bin/trafficquota --once
iptables -t mangle -L -v -x -n
```

### نکته فنی

در معماری فعلی SSH، بایت‌های اولیه ورودی به خود listener سرویس SSH همیشه با اطمینان قابل انتساب به یک کاربر نیستند. ماژول سهمیه، TX پردازش کاربر و RX برگشتی اتصال‌های علامت‌گذاری‌شده را حساب می‌کند؛ بنابراین برای SSH tunneling مناسب است، اما ممکن است مقدار کمی از ورودی اولیه نشست در شمارش per-user لحاظ نشود.

## هشدار امنیتی

قبل از استفاده در محیط واقعی، تنظیمات SSH، پورت‌ها، فایروال و فایل‌های حساس را بررسی کنید. کلیدهای خصوصی و گواهی‌های خصوصی پروژه اصلی عمداً در این مخزن عمومی قرار داده نشده‌اند و باید روی سرور مقصد به‌صورت امن ایجاد یا نصب شوند.
