<div align="center">

# rOn

**Bitta skill. Kamroq token. Sifatliroq ish.**

Claude uchun hammasi-bir-joyda, doim yoqiq skill: istalgan tilda qisqa javob, fayllarni birma-bir ochish o'rniga loyiha xaritasi va "reja → bajarish → tekshirish" tartibi.

[English](README.md)

</div>

---

## O'rnatish

> Claude Code o'rnatilgan bo'lishi kerak. Node.js ixtiyoriy (faqat CodeBurn uchun). Python shart emas.

**Windows — PowerShell**
```powershell
irm https://raw.githubusercontent.com/RazicoFF/ron/main/install.ps1 | iex
```

**Windows — CMD**
```bat
curl -fsSL https://raw.githubusercontent.com/RazicoFF/ron/main/install.cmd -o "%TEMP%\ron-install.cmd" && "%TEMP%\ron-install.cmd"
```

**macOS / Linux / WSL**
```bash
curl -fsSL https://raw.githubusercontent.com/RazicoFF/ron/main/install.sh | bash
```

Keyin yangi Claude Code sessiyasini oching va Context7'ga bir marta kiring (bepul, limit kattaroq): `/mcp` → **context7** → **Authenticate**. API kalit ma'qul bo'lsa: [context7.com/dashboard](https://context7.com/dashboard) dan bepul kalit olib, `CONTEXT7_API_KEY` muhit o'zgaruvchisiga yozing va installer'ni ishga tushiring.

Installer oxirida har bir qism tekshiriladi (`[ok]` / `[--]`). Yangilash uchun shu buyruqni qayta ishga tushiring. Oldingi nusxa `~/.claude/ron-backup` papkasida saqlanadi.

## Claude ilovalari (web, Desktop, telefon)

1. **[ron.zip](https://github.com/RazicoFF/ron/releases/latest/download/ron.zip)** ni yuklab oling.
2. Claude'da **Customize → Skills → + → Create skill → Upload a skill** bo'limiga kirib, `ron.zip` ni yuklang (Code execution yoqilgan bo'lishi kerak).
3. Doim yoqiq bo'lishi uchun **Settings → Profile → personal preferences** ga yozing: `Always use the rOn skill in every conversation.`

Ilovalarda yozish uslubi va ish tartibi to'liq ishlaydi. Graphify va Context7 faqat Claude Code'da ishlaydi.

## Ichida nima bor
- **Qisqa javob**: avval javob, hech bir fakt tushib qolmaydi.
- **Arzon manbadan boshlash**: kontekst → Graphify → qidiruv → Context7 → internet.
- **Ish tartibi**: brainstorm → plan → execute → TDD → debug → tekshirish → review.
- **Avval borini ishlatish**: yangi kod yozishdan oldin mavjud kod va kutubxonalar.
- **Graphify**, **Context7**, **CodeBurn**.

## Boshqaruv
- `/ron` — qo'lda chaqirish.
- "oddiy rejim" — qisqa uslubni o'chiradi; "rOn rejim" — qayta yoqadi.

## Litsenziya
MIT © 2026 RazicoFF. Ish tartibi [obra/superpowers](https://github.com/obra/superpowers) (MIT) g'oyalari asosida qayta yozilgan, batafsil: [THIRD_PARTY_NOTICES.md](THIRD_PARTY_NOTICES.md). Anthropic va boshqa loyihalar bilan rasmiy bog'liqlik yo'q.
