# Come si pubblica una versione

Procedura per pubblicare una nuova versione di PxStation Linux su GitHub
(`github.com/LucaMaroglio/pxstation-linux`). I tag sono il solo numero di versione, senza `v`
(`0.3.1`, `0.3.2`, …).

## 1. Preparare la versione

1. Aumentare `VERSION` in `pxstation/__init__.py`.
2. Aggiungere la voce `<release>` in `data/org.linuxspiceclient.LinuxSpiceClient.metainfo.xml`.
3. Aggiungere la sezione «Novità di PxStation Linux X.Y.Z» nel README e aggiornare il nome del
   pacchetto nel comando `sudo apt install ./dist/pxstation-linux_X.Y.Z_all.deb`.
4. Scrivere le note in `docs/note-di-rilascio/X.Y.Z.md`, in italiano e in inglese.
5. Controllare che tutto sia in ordine:

   ```bash
   python3 -m unittest discover -s tests -t .
   appstreamcli validate --no-net data/org.linuxspiceclient.LinuxSpiceClient.metainfo.xml
   ```

6. Fare il commit e il push su `main`.

## 2. Costruire il pacchetto

Va fatto **dopo** il commit. Le date dei file nel pacchetto vengono dall'ultimo commit, quindi due
build dello stesso commit producono un file identico.

```bash
packaging/deb/build-deb.sh --lint
cd dist && sha256sum pxstation-linux_X.Y.Z_all.deb > SHA256SUMS && cd ..
```

Per una prova facoltativa su una macchina di test, installa il pacchetto e avvia il programma dal
menu:

```bash
sudo apt install ./dist/pxstation-linux_X.Y.Z_all.deb
```

## 3. Creare la release su GitHub (dal sito)

1. Aprire <https://github.com/LucaMaroglio/pxstation-linux/releases/new>.
2. **Choose a tag**: scrivere `X.Y.Z` e scegliere «Create new tag: X.Y.Z on publish».
   **Target**: `main`.
3. **Previous tag**: la versione precedente (serve a «Generate release notes» per il confronto).
4. **Release title**: `PxStation Linux X.Y.Z`.
5. **Descrizione**: incollare il contenuto di `docs/note-di-rilascio/X.Y.Z.md`.
6. **Attach binaries**: trascinare `dist/pxstation-linux_X.Y.Z_all.deb` e `dist/SHA256SUMS`.
   GitHub aggiunge da solo gli archivi del codice sorgente (zip e tar.gz).
7. Lasciare spuntato **Set as the latest release** e premere **Publish release**.

In alternativa, con la GitHub CLI (`gh`, da installare e autenticare con `gh auth login`):

```bash
gh release create X.Y.Z --target main --title "PxStation Linux X.Y.Z" \
    --notes-file docs/note-di-rilascio/X.Y.Z.md \
    dist/pxstation-linux_X.Y.Z_all.deb dist/SHA256SUMS
```

## 4. Dopo la pubblicazione

```bash
git fetch --tags
```

Così il tag creato da GitHub arriva anche nella copia locale. Controllare infine che i file
allegati si scarichino e che `sha256sum -c SHA256SUMS` dia `OK`.
