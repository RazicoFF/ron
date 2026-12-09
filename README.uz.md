<div align="center">

# rOn

**Bitta skill. Kamroq token. Sifatliroq ish.**

Claude uchun hammasi-bir-joyda, doim yoqiq skill: istalgan tilda qisqa javob, fayllarni birma-bir ochish o'rniga loyiha xaritasi va "reja → bajarish → tekshirish" tartibi.

[![Release](https://img.shields.io/github/v/release/RazicoFF/ron)](https://github.com/RazicoFF/ron/releases)
![License: MIT](https://img.shields.io/badge/license-MIT-green)

[English](README.md)

</div>

---

## O'rnatish

> [Claude Code](https://docs.anthropic.com/en/docs/claude-code) o'rnatilgan bo'lishi kerak. Node.js ixtiyoriy (faqat CodeBurn uchun). Python shart emas: Graphify `uv` orqali o'rnatiladi, `uv` o'z Python'ini o'zi olib keladi.

**Windows — PowerShell**
```powershell
irm https://raw.githubusercontent.com/RazicoFF/ron/main/install.ps1 | iex
```

**Windows — CMD**
```bat
curl -fsSL https://raw.githubusercontent.com/RazicoFF/ron/main/install.cmd -o "%TEMP%\ron-install.cmd" && "%TEMP%\ron-install.cmd"
```

**macOS / Linux / WSL — curl**
```bash
curl -fsSL https://raw.githubusercontent.com/RazicoFF/ron/main/install.sh | bash
```

**macOS / Linux / WSL — wget**
```bash
wget -qO- https://raw.githubusercontent.com/RazicoFF/ron/main/install.sh | bash
```

**Manba koddan (git bilan, istalgan OS)**
```bash
git clone https://github.com/RazicoFF/ron.git
cd ron
./install.sh            # macOS / Linux / WSL
.\install.ps1           # Windows PowerShell
install.cmd             # Windows CMD
```
Uchala installer ham lokal nusxadagi fayllarni o'rnatadi.

Keyin **yangi Claude Code sessiyasini oching** va Context7'ga bir marta kiring (bepul, limit kattaroq): `/mcp` → **context7** → **Authenticate**. API kalit ma'qul bo'lsa: [context7.com/dashboard](https://context7.com/dashboard) dan bepul kalit olib, `CONTEXT7_API_KEY` muhit o'zgaruvchisiga yozing va installer'ni ishga tushiring.

Yangilash uchun shu buyruqni qayta ishga tushiring.

<details>
<summary><b>Installer nima qiladi</b></summary>

| Qadam | Qayerga |
|---|---|
| Skill'ni nusxalaydi (`SKILL.md` + `references/`) | `~/.claude/skills/ron` |
| Ikkita arzon subagent qo'shadi: `ron-scout` (Haiku, faqat o'qiydi) va `ron-worker` (Sonnet) | `~/.claude/agents` |
| Har sessiyada yoqadi | `~/.claude/CLAUDE.md` ga bitta import qatori |
| Graphify (loyiha xaritasi) | `uv tool install --python 3.13 graphifyy` |
| Context7 (kutubxonalarning yangi hujjatlari), OAuth bilan masofaviy server | `claude mcp add --scope user --transport http context7 https://mcp.context7.com/mcp/oauth` |
| CodeBurn (token xarajati hisoboti), npm bo'lsa | `npm install -g codeburn` |
| Har bir qismni tekshiradi: `[ok]` / `[--]` | |

Qayta ishga tushirish xavfsiz: skill yangilanadi, o'rnatilgan narsalar o'tkazib yuboriladi. Eski lokal (npx) Context7 sozlamasi masofaviy server bilan almashtiriladi. Oldingi nusxa `~/.claude/ron-backup` papkasida saqlanadi.
</details>

---

## Claude ilovalari (web, Desktop, telefon)

1. **[ron.zip](https://github.com/RazicoFF/ron/releases/latest/download/ron.zip)** ni yuklab oling.
2. Claude'da **Customize → Skills → + → Create skill → Upload a skill** bo'limiga kirib, `ron.zip` ni yuklang (Code execution yoqilgan bo'lishi kerak; web'da qo'shilgan skill Desktop va telefonda ham chiqadi).
3. Doim yoqiq bo'lishi uchun **Settings → Profile → personal preferences** ga yozing:
   ```
   Always use the rOn skill in every conversation.
   ```

Ilovalarda yozish uslubi va ish tartibi (reja, debug, tekshirish, review) to'liq ishlaydi. Graphify va Context7 lokal dasturchi vositalari, shuning uchun faqat Claude Code'da ishlaydi.

---

## Ichida nima bor

| Qism | Nima qiladi |
|---|---|
| **Qisqa javob** | Avval javob. Qisqa gaplar. Kod, yo'l, raqam va xatolar so'zma-so'z saqlanadi. |
| **Arzon manbadan boshlash** | Kontekst → Graphify xaritasi → aniq qidiruv → Context7 → internet. O'zgarmagan faylni qayta o'qimaydi. |
| **Vazifa hajmiga qarab ish** | Kichik vazifa: darhol bajaradi. Katta vazifa: brainstorm → plan → execute. |
| **TDD va debug** | Avval yiqiladigan test; tuzatishdan oldin asl sababni topadi; 3 ta muvaffaqiyatsiz urinishdan keyin to'xtaydi. |
| **Tekshirish** | Haqiqiy buyruq natijasisiz "tayyor" demaydi. |
| **Review va yakun** | Haqiqiy diff'ni o'zi ko'rib chiqadi, keyin merge / PR / qoldirish — tanlov sizda. |
| **Avval borini ishlatish** | Mavjud kod → standart kutubxona → platforma imkoniyati → mavjud bog'liqlik → faqat keyin yangi kod. |
| **Arzon modellarga topshirish** | Ko'p o'qiladigan ish `ron-scout` (Haiku) ga, mexanik tahrirlar `ron-worker` (Sonnet) ga beriladi; qarorlar asosiy modelda qoladi. Mos kelganda `/model opusplan`, `/model sonnet` va `/effort low` ni taklif qiladi. |
| **Graphify** | Kodingizning lokal bilim grafini quradi (bepul, API kalitsiz), Claude bitta xaritani o'qiydi. |
| **Context7** | Taxmin qilish o'rniga kutubxonaning joriy, versiyaga mos hujjatlarini oladi. |
| **CodeBurn** | Tokenlar qayerga ketganini ko'rish uchun `codeburn today` ni taklif qiladi. |

---

## Boshqaruv

Hech narsa o'rganish shart emas: Claude bilan odatdagidek gaplashing. Ixtiyoriy buyruqlar (istalgan tilda):

| Ayting | Natija |
|---|---|
| `/ron` | Skill'ni qo'lda chaqirish (Claude Code) |
| "oddiy rejim" / "normal mode" | Qisqa uslubni shu suhbatda o'chiradi |
| "rOn rejim" / "rOn mode" | Qayta yoqadi |

---

## Savol-javob

**Faqat o'zbek / ingliz tilida ishlaydimi?**
Yo'q. rOn siz yozgan tilda javob beradi.

**Qo'shimcha token sarflaydimi?**
Ha, ozgina: `SKILL.md` (taxminan 1000 token) sessiya boshida yuklanadi; batafsil fayllar faqat kerak bo'lganda o'qiladi. Ikki kichik sinovda (har birida 4 ta qisqa savol, Sonnet) chiqish tokenlari 18–28% kam, javoblar 27–33% qisqa bo'ldi, lekin bunday qisqa, bir martalik savollarda umumiy xarajat ko'proq chiqdi, chunki skill har chaqiruvda yuklanadi. Asosiy tejash model tanlovidan keladi (`opusplan`, Sonnet/Haiku subagentlar, past `/effort`); u sinovlarda bular tekshirilmagan.

**Windows'da Graphify o'rnatilmadi.**
Graphify Python 3.11–3.14 ni qo'llaydi. Installer 3.13 ni tanlaydi. Baribir o'rnatilmasa: `uv tool install --python 3.13 graphifyy`.

**Qanday o'chiraman?**
1. `~/.claude/skills/ron`, `~/.claude/ron-backup`, `~/.claude/agents/ron-scout.md` va `~/.claude/agents/ron-worker.md` ni o'chiring.
2. `~/.claude/CLAUDE.md` dan shu uch qatorni o'chiring:
   ```
   # Default work mode
   Always work in rOn mode (rules below), from the first message of every session.
   @~/.claude/skills/ron/SKILL.md
   ```
3. Ixtiyoriy, vositalar: `uv tool uninstall graphifyy`, `claude mcp remove context7 -s user`, `npm uninstall -g codeburn`.

---

## Litsenziya

MIT © 2026 RazicoFF. Ish tartibi fayllari [obra/superpowers](https://github.com/obra/superpowers) (MIT © 2025 Jesse Vincent) g'oyalari asosida qisqartirib qayta yozilgan; `SKILL.md` dagi to'g'rilik qoidalari [DietrichGebert/ponytail](https://github.com/DietrichGebert/ponytail) (MIT © 2026 DietrichGebert) g'oyalaridan olingan. Batafsil: [THIRD_PARTY_NOTICES.md](THIRD_PARTY_NOTICES.md). Graphify va Context7 bu repoga kiritilmagan, installer ularni rasmiy manbalardan o'z litsenziyalari bilan yuklaydi. rOn mustaqil loyiha: Anthropic, Superpowers, Ponytail, Graphify, Context7 yoki CodeBurn mualliflari bilan rasmiy bog'liqlik yo'q.
