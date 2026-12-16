# Attune translation glossary

Every translation uses these terms. A term not listed here is translated
naturally, then added here if it comes up again. Proposals for new terms go to
`.superpowers/sdd/translation/morning-notes.md`.

## Rules (owner, 2026-12-10)

- **"You" is informal everywhere:** de *du* (capitalised only at the start of
  a sentence), fr *tu*, es *tú*, it *tu*, pt *você* (Brazilian).
- **Portuguese is Brazilian** Portuguese, kept in `app_pt.arb`.
- **Names that stay in English, never translated or inflected:** Attune,
  Plus, Couples (the plan name), Pulse. Store and platform names stay as they
  are: Apple, Google, App Store, Google Play, WhatsApp.
- **Feature names are translated**, using the table below, and keep their
  capital letter where English has one.
- **Placeholders** (`{name}`, `{count}`, `{date}`…) stay exactly as they are,
  untranslated. ICU `plural`/`select` keep their keywords (`=0`, `one`,
  `other`, …) and the variable name. Add the plural forms the language needs
  (`one`/`other` is enough for all five).
- **Safety, crisis and support text** (`support_`, Healing pause, safety
  checks, blocking and reporting) keeps its meaning exactly: no softening, no
  added advice, no dropped condition. Opus checks every line.
- **Money text** (prices, Plus, Couples, trials, renewals) keeps every
  condition: when it renews, what happens when it ends, who pays.
- **Tone:** warm, plain and calm, as in English. Short, whole sentences. No
  slang, no exclamation marks unless the English has one.
- **Fluid wording:** whole sentences that name the thing ("Delete this trip
  plan?"), never clipped fragments.
- **Dates and numbers** are never written into the text; they come in through
  placeholders and are formatted by the app.

## Product names (stay English)

| English | de | es | fr | it | pt |
|---|---|---|---|---|---|
| Attune | Attune | Attune | Attune | Attune | Attune |
| Plus | Plus | Plus | Plus | Plus | Plus |
| Couples (plan) | Couples | Couples | Couples | Couples | Couples |
| Pulse | Pulse | Pulse | Pulse | Pulse | Pulse |

## Feature names (translated)

| English | de | es | fr | it | pt |
|---|---|---|---|---|---|
| Planning | Planung | Planes | Planification | Pianificazione | Planejamento |
| Together | Zusammen | Juntos | Ensemble | Insieme | Juntos |
| Journal | Tagebuch | Diario | Journal | Diario | Diário |
| Reflection journal | Reflexionstagebuch | Diario de reflexión | Journal de réflexion | Diario di riflessione | Diário de reflexão |
| Opinions | Meinungen | Opiniones | Avis | Opinioni | Opiniões |
| Games | Spiele | Juegos | Jeux | Giochi | Jogos |
| Chat | Chat | Chat | Discussion | Chat | Conversa |
| Stories | Storys | Historias | Stories | Storie | Stories |
| Dating | Dating | Citas | Rencontres | Incontri | Encontros |
| Healing | Heilung | Sanación | Guérison | Guarigione | Cura |
| About us | Über uns | Sobre nosotros | À propos de nous | Su di noi | Sobre nós |
| Days together | Tage zusammen | Días juntos | Jours ensemble | Giorni insieme | Dias juntos |
| Date night | Date-Abend | Noche de cita | Soirée en amoureux | Serata di coppia | Noite a dois |
| Check-in | Check-in | Check-in | Point du jour | Check-in | Check-in |
| To-dos | Aufgaben | Pendientes | À faire | Cose da fare | Tarefas |
| Reminders | Erinnerungen | Recordatorios | Rappels | Promemoria | Lembretes |
| Quiet for a while | Eine Weile ruhig | Un tiempo en calma | Un peu de calme | Un po' di quiete | Um tempo em silêncio |
| Couple map | Paarkarte | Mapa de pareja | Carte du couple | Mappa di coppia | Mapa do casal |
| Timeline | Zeitleiste | Cronología | Chronologie | Cronologia | Linha do tempo |
| Memories | Erinnerungen | Recuerdos | Souvenirs | Ricordi | Memórias |
| Dictation | Diktat | Dictado | Dictée | Dettatura | Ditado |
| Settings | Einstellungen | Ajustes | Réglages | Impostazioni | Configurações |
| Help | Hilfe | Ayuda | Aide | Aiuto | Ajuda |

Note: German uses *Erinnerungen* for both Reminders and Memories. Where both
appear on one screen, Memories is *Andenken*.

## Relationship words

| English | de | es | fr | it | pt |
|---|---|---|---|---|---|
| partner | Partner | pareja | partenaire | partner | parceiro |

Gender: the app never knows the partner's gender. Where the text has the
partner's name placeholder, use it instead of the word. Otherwise use the form
in the table, which each language accepts as the general word (pt: *parceiro*
as the general form; es *pareja* and fr *partenaire* are already neutral).

| English | de | es | fr | it | pt |
|---|---|---|---|---|---|
| couple | Paar | pareja | couple | coppia | casal |
| dating (stage) | wir daten | saliendo juntos | on se fréquente | ci frequentiamo | namorando |
| engaged | verlobt | comprometidos | fiancés | fidanzati | noivos |
| married | verheiratet | casados | mariés | sposati | casados |
| match (Dating) | Match | match | match | match | match |
| link (accounts) | verbinden | vincular | relier | collegare | vincular |
| invite | einladen | invitar | inviter | invitare | convidar |

## Common actions (buttons)

| English | de | es | fr | it | pt |
|---|---|---|---|---|---|
| Continue | Weiter | Continuar | Continuer | Continua | Continuar |
| Get started | Los geht's | Empezar | Commencer | Inizia | Começar |
| Not now | Nicht jetzt | Ahora no | Pas maintenant | Non ora | Agora não |
| Cancel | Abbrechen | Cancelar | Annuler | Annulla | Cancelar |
| Done | Fertig | Listo | OK | Fatto | Pronto |
| Save | Speichern | Guardar | Enregistrer | Salva | Salvar |
| Delete | Löschen | Eliminar | Supprimer | Elimina | Excluir |
| Remove | Entfernen | Quitar | Retirer | Rimuovi | Remover |
| Edit | Bearbeiten | Editar | Modifier | Modifica | Editar |
| Skip | Überspringen | Omitir | Passer | Salta | Pular |
| Back | Zurück | Atrás | Retour | Indietro | Voltar |
| Close | Schließen | Cerrar | Fermer | Chiudi | Fechar |
| Read more | Mehr lesen | Leer más | En savoir plus | Leggi di più | Ler mais |
| Try again | Nochmal versuchen | Intentar de nuevo | Réessayer | Riprova | Tentar de novo |
| Send | Senden | Enviar | Envoyer | Invia | Enviar |
| Share | Teilen | Compartir | Partager | Condividi | Compartilhar |
| Block | Blockieren | Bloquear | Bloquer | Blocca | Bloquear |
| Report | Melden | Denunciar | Signaler | Segnala | Denunciar |
| Unmatch | Match auflösen | Deshacer match | Annuler le match | Annulla il match | Desfazer match |
| Insert | Einfügen | Insertar | Insérer | Inserisci | Inserir |
| Use template | Vorlage verwenden | Usar plantilla | Utiliser le modèle | Usa il modello | Usar modelo |
| Start blank | Leer beginnen | Empezar en blanco | Partir de zéro | Inizia da zero | Começar do zero |
| Pick dates | Daten wählen | Elegir fechas | Choisir les dates | Scegli le date | Escolher datas |
| Lock it in | Festlegen | Confirmarlo | C'est décidé | Conferma | Confirmar |
| Sign in | Anmelden | Iniciar sesión | Se connecter | Accedi | Entrar |
| Sign out | Abmelden | Cerrar sesión | Se déconnecter | Esci | Sair |
| Turn on / off | Einschalten / Ausschalten | Activar / Desactivar | Activer / Désactiver | Attiva / Disattiva | Ativar / Desativar |

## Legal and account

| English | de | es | fr | it | pt |
|---|---|---|---|---|---|
| Terms of Service | Nutzungsbedingungen | Términos del servicio | Conditions d'utilisation | Termini di servizio | Termos de Serviço |
| Privacy Policy | Datenschutzerklärung | Política de privacidad | Politique de confidentialité | Informativa sulla privacy | Política de Privacidade |
| account | Konto | cuenta | compte | account | conta |
| verification / verified | Verifizierung / verifiziert | verificación / verificado | vérification / vérifié | verifica / verificato | verificação / verificado |
| ID check | Ausweisprüfung | verificación de identidad | vérification d'identité | verifica dell'identità | verificação de identidade |
| subscription | Abo | suscripción | abonnement | abbonamento | assinatura |
| free month | Gratismonat | mes gratis | mois gratuit | mese gratuito | mês grátis |
