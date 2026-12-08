# Alerte WhatsApp mli t7ll session f PC (Windows)

Kol mra chi wa7d kaydir **login**, kay**unlocki** l-PC, wla kaydkhl b **Remote Desktop**,
kayjik message f WhatsApp fih smiya dyal l-PC, l-utilisateur w l-wa9t.

## 1. Khod API key mn CallMeBot (fabor)

1. Mchi l <https://www.callmebot.com/blog/free-api-whatsapp-messages/> w khod l-numero dyal CallMeBot
   li m3ti tma (kaybddl mn wa9t l wa9t).
2. Zid had l-numero f contacts dyalek.
3. Sift lih f WhatsApp had l-message: `I allow callmebot to send me messages`
4. Ghadi yrdd 3lik b **API key**. Khbih.

## 2. Installi f PC

1. Telecharger l-dossier `windows-login-alert` f PC.
2. Clicki b droite 3la **Start** > **Terminal (Admin)** wla **Windows PowerShell (Admin)**.
3. Dkhl l-dossier w lanci:

   ```powershell
   cd "$HOME\Downloads\windows-login-alert"
   powershell -ExecutionPolicy Bypass -File .\install.ps1
   ```

4. 3tih numero dyalek (b `+212...`) w l-API key. Ghadi ysift lik message dyal test.

## 7ayd l-alerte

```powershell
powershell -ExecutionPolicy Bypass -File .\uninstall.ps1
```

## Molahadat

- Khass l-PC ykon connecté l internet bach ysift l-message (kay3awd y7awl 7ta 2 d9ay9).
- Ila ma wslatch, chouf `C:\ProgramData\LoginAlert\alert.log`.
- CallMeBot kaysift **message**, machi appel. Appel f WhatsApp ma kaynch f had l-service.
