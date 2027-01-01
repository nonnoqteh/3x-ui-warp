<div align="center">

# ☁️ WARP × 3X-UI

**مسیریابی انتخابی سرویس‌های گوگل در پنل سنایی**

[شروع سریع](#start) · [تنظیم پنل](#panel) · [تست اتصال](#test) · [رفع مشکل](#help)

</div>

با همان اینباند و کانفیگ فعلی کاربران، مشخص کنید کدام دامنه‌ها از WARP عبور کنند.

| مقصد | مسیر در این نمونه |
| ---: | :--- |
| Gemini، AI Studio و سایر دامنه‌های فهرست | ☁️ WARP ‏(`warp-out`) |
| بقیهٔ مقصدهای مجاز | 🌐 اینترنت سرور ‏(`direct`) |

<a id="start"></a>

## 🚀 شروع سریع

این راهنما برای **Ubuntu 22.04 یا 24.04** با systemd و نصب مستقیم 3X-UI روی همان سرور است.

بدون Git و بدون ورود به گیت‌هاب، با کاربر root در پوشهٔ خانگی اجرا کنید. هر دستور [اسکریپت](warp.sh) را با نام `warp.sh` ذخیره می‌کند و فایل هم‌نام را جایگزین می‌کند. پیش از اجرا محتوای آن را بررسی کنید.

**وارپ از قبل نصب است؟** فقط اتصال را بررسی کنید.

~~~bash
curl -fsSL https://raw.githubusercontent.com/nonnoqteh/3x-ui-warp/main/warp.sh -o warp.sh && bash warp.sh check
~~~

اگر `warp=on` یا `warp=plus` دیدید، مستقیم به [تنظیم پنل](#panel) بروید.

**نصب تازه**

~~~bash
curl -fsSL https://raw.githubusercontent.com/nonnoqteh/3x-ui-warp/main/warp.sh -o warp.sh && bash warp.sh install
~~~

اگر curl نصب نیست، ابتدا `apt-get update && apt-get install -y curl ca-certificates` را اجرا کنید.

اسکریپت WARP را نصب یا به‌روزرسانی می‌کند، ثبت‌نام قبلی را نگه می‌دارد و اتصال را می‌آزماید. در اولین اجرا ممکن است Cloudflare تأیید شرایط را بخواهد. پیام **WARP OK** یعنی پروکسی آماده است.

> [!IMPORTANT]
> نصب، حالت WARP را به Proxy تغییر می‌دهد. اگر دسترسی شما به تونل سراسری فعلی وابسته است، ابتدا راه دسترسی جایگزین فراهم کنید. پورت `40000` را عمومی نکنید.

<a id="panel"></a>

## ⚙️ تنظیم پنل در ۳ قدم

اسکریپت تنظیمات پنل را تغییر نمی‌دهد. ابتدا بکاپ بگیرید. اگر بکاپ قبلی را برگردانده‌اید، موارد زیر را بررسی کنید تا خروجی یا قانون تکراری نسازید.

### ۱. خروجی WARP را بسازید

در **Outbounds → Add Outbound** این مقادیر را وارد کنید یا [نمونهٔ خروجی](outbound.json) را ببینید.

| فیلد | مقدار |
| --- | --- |
| Protocol | `socks` |
| Tag | `warp-out` |
| Address | `127.0.0.1` |
| Port | `40000` |
| Authentication | خاموش |

### ۲. دامنه‌ها را انتخاب کنید

در **Routing → Routing Rules → + Routing Rules** یک قانون فعال بسازید. این فهرست را در **Domain** کپی کنید. اگر فرم هر دامنه را جدا می‌گیرد، بعد از هر مورد Enter بزنید.

~~~text
domain:gemini.google.com,domain:aistudio.google.com,domain:antigravity.google,domain:antigravity.com,domain:google.com,domain:googleapis.com,domain:gstatic.com,domain:googleusercontent.com
~~~

- **Outbound Tag** را روی `warp-out` بگذارید.
- **Inbound Tags** و سایر شرط‌ها را خالی بگذارید تا قانون روی همهٔ اینباندها اعمال شود.
- [قانون WARP](routing.json) را بعد از قوانین API، مسدودسازی IP خصوصی و BitTorrent و پیش از قانون عمومی `direct` قرار دهید. خروجی پیش‌فرض همان `direct` بماند.

> [!TIP]
> فقط Gemini را می‌خواهید؟ `domain:google.com` همهٔ زیردامنه‌های `google.com`، از جمله `www.google.com` را هم پوشش می‌دهد. برای محدود کردن مسیر، فهرست را به دامنه‌های مورد نیازتان کاهش دهید.

### ۳. تغییرات را اعمال کنید

اگر مقصد به شکل IP به سرور می‌رسد، در اینباند فعلی **Sniffing** را با گزینه‌های **HTTP، TLS، QUIC و Route Only** فعال کنید. تشخیص دامنه همیشه ممکن نیست.

**Save** را بزنید و در زمان مناسب دستور زیر را اجرا کنید. اتصال کاربران ممکن است لحظه‌ای قطع شود.

~~~bash
x-ui restart
~~~

<a id="test"></a>

## ✅ از کجا بفهمیم کار می‌کند؟

۱. در **Route Tester** دو مقصد را مقایسه کنید. با تنظیمات بالا، `gemini.google.com` باید به `warp-out` و `example.org` به `direct` برسد.

۲. روی سرور دستور زیر را اجرا کنید و هم‌زمان با کانفیگ کاربر [Gemini](https://gemini.google.com) را باز کنید.

~~~bash
watch -n 1 'ss -ntp | grep :40000'
~~~

دیدن `ESTAB` بین Xray و `warp-svc` اتصال محلی را تأیید می‌کند. برای بررسی مسیر دقیق یک درخواست، دامنه و تگ خروجی آن را در لاگ دسترسی Xray، اگر فعال است، ببینید. با **Ctrl+C** خارج شوید.

<a id="help"></a>

## 🛠 رفع مشکل و بازگشت

<details>
<summary>وارپ وصل نمی‌شود یا پورت 40000 بسته است</summary>

وضعیت، حالت Proxy، پورت و آخرین پیام‌های سرویس را بررسی کنید.

~~~bash
warp-cli status
warp-cli settings
journalctl -u warp-svc -n 50
~~~

اگر پیام ثبت‌نام قبلی را دیدید، با `warp-cli registration show` آن را بررسی کنید. نیازی به حذف ثبت‌نام نیست. برای اتصال دوباره اجرا کنید.

~~~bash
warp-cli mode proxy && warp-cli connect
~~~

در صورت نیاز سرویس را با `systemctl restart warp-svc` راه‌اندازی مجدد کنید.

</details>

<details>
<summary>وارپ سالم است ولی مسیر اشتباه انتخاب می‌شود</summary>

ترتیب قوانین، یکسان بودن تگ `warp-out` در هر دو بخش و تشخیص دامنه را بررسی کنید. اگر پنل داخل Docker با شبکهٔ جدا اجرا می‌شود، `127.0.0.1` به خود کانتینر اشاره می‌کند و این تنظیمات نیاز به تغییر دارند.

</details>

<details>
<summary>چطور به مسیر قبلی برگردم؟</summary>

ابتدا قانون WARP را غیرفعال کنید، **Save** را بزنید و `x-ui restart` را اجرا کنید. اگر سرویس دیگری از WARP استفاده نمی‌کند، اتصال را قطع کنید.

~~~bash
warp-cli disconnect
~~~

</details>

---

[راهنمای لینوکس Cloudflare](https://developers.cloudflare.com/warp-client/get-started/linux/) · [مخزن بسته‌ها](https://pkg.cloudflareclient.com/) · [پروژهٔ 3X-UI](https://github.com/MHSanaei/3x-ui)
