# Korta gel! (RallyMatch) — Sürüm Öncesi Manuel Test Planı

> Kaynaklar: birleştirilmiş PR'lar #1–#68, `rallly_flutter/lib/` kodu (beklenen sonuçlar koddan doğrulandı), `CLAUDE.md`, `docs/project_notes/` (decisions, bugs, issues, key_facts), `docs/release_notes/` (1.0.0-6 … -12), `tasks/todo.md`. Son güncelleme: 2026-12-27 akşam (main: 1.0.0+12; (12) Play'de incelemede. "lobi" → "açık maç", Açık Maçlar sekmesi ve kadro 1/2/3 (12)'de ve web'de. Ad soyad 50 karakter sınırı (PR #67) yalnız web'de, Play'e (13) ile gelecek. Eski "lobi" bildirimleri veritabanında düzeltildi).

## 1. Kısa giriş

**Amaç:** Her production sürümünden önce uygulamanın kurallarını (iş mantığını) ve daha önce bozulmuş yerleri elle doğrulamak. Otomatik testler (analyze + ~804 test, 2026-12-27) mantığı kapsar; gerçek font/genişlik, gerçek cihaz, e-posta teslimi, push, Play'den kurulum ve canlı veritabanı burada test edilir.

**Ne zaman:** Play'e (Kapalı test – Alpha) yeni `.aab` yüklemeden önce yerel/debug build'de, yükledikten sonra Play'den kurulu build'de; web için `firebase deploy` sonrası kortagel.com üzerinde.

**Hangi kapsam:**
- **Her sürüm:** Bölüm 3.0'daki **Hızlı duman testi** (≈30–40 dk) + Bölüm 3.24 REL kontrol listesi.
- **Büyük sürüm** (yeni özellik, veri katmanı/auth/yönlendirme değişikliği, OTP gibi sunucu ayarı geçişi): tüm **P0 + P1** senaryolar. **P2**'leri ilgili alan değiştiyse çalıştır.

**Öncelik etiketleri:**
- **P0** — kırılırsa sürüm çıkmaz (giriş, ana akışlar, veri kaybı, geçmişte bozulmuş yerler).
- **P1** — önemli kural/akış; büyük sürümde mutlaka.
- **P2** — kenar durum, kozmetik, operasyonel; zaman varsa veya alan değiştiyse.

**Nasıl işaretlenir:**
- Geçen senaryonun kutusunu `- [x]` yap. Kalırsa boş bırak, altına not ve sürüm yaz; sonuç tablosuna (Bölüm 5) ekle.
- "Bilinen" diye işaretli davranışlar Bölüm 4'te listelidir — hata olarak açma, sadece değişmiş mi diye bak.
- "Kaynak" satırı: PR numarası, ADR, bugs.md başlığı veya `dosya:satır` (kod `rallly_flutter/lib/` altında).

**Yazım düzeni:**

```
- [ ] **ID** · P0 · Başlık
  Ön koşul: … (varsa)
  Adımlar: 1) … 2) …
  Beklenen: …
  Kaynak: …
```

Hesaplar: **A**, **B**, **C**, **D** (Bölüm 2.1). Cihazlar: **AND** = Android (Play build), **W** = web 360px (telefon ya da DevTools), **D** = masaüstü tarayıcı.

Arayüz etiketleri Türkçe arayüzdeki gerçek metinlerdir (`lib/l10n/app_tr.arb`).

---

## 2. Ön koşullar

### 2.1 Test hesapları
- **En az 2 hesap** (A ve B); açık maç / kadro / oturum izolasyonu testleri için **3–4 hesap** (A organizatör, B, C, D). Hepsi **tamamlanmış profilli** olmalı (ad + soyad + konum).
- Gmail `+` alias yöntemi: `<adın>+t1@gmail.com`, `<adın>+t2@gmail.com` … Supabase'de ayrı kullanıcıdır, kodlar aynı gelen kutusuna düşer. Silme testi için **ayrı, atılabilir** bir alias (`+sil1`) kullan.
- **Gerçek kullanıcılara mesaj, maç isteği, açık maça katılım, sonuç gönderme.** Oyuncu listesi canlı veritabanından gelir; yalnız kendi test hesaplarına işlem yap. Sonuç Kaydet'te rakip artık boş gelir ("RAKİP SEÇ"); yine de kendi test hesabını seçtiğinden emin ol.
- Test hesaplarına gerçek kişi adı verme (repo ve ekran görüntüleri public olabilir). Ekran görüntüsü paylaşırken gerçek kullanıcı kartlarını kırp.
- Test bittikten sonra sahte açık maçları kapat; atılabilir hesabı sil.

### 2.2 Cihazlar
| Kısaltma | Cihaz | Not |
|---|---|---|
| AND | Gerçek Android telefon, **Play'den kurulu** Alpha build | Ayrıca bir kez debug/APK build ile de denenebilir |
| W | kortagel.com, 360×740 görünüm (telefon veya DevTools) | Ek: Chrome/Edge "uygulamayı yükle", iOS Safari "ana ekrana ekle" |
| D | Masaüstü tarayıcı | Geniş ekran; panoya kopyalama (davet linki) burada denenir |

İki hesaplı akışlar için en pratik düzen: **A = AND (telefon), B = W veya ikinci telefon.** Push yalnız Android'de olduğundan push adımlarında alıcı hesap telefonda olmalı.

iOS uygulaması yok ve web'de Firebase anahtarı **yok** (bkz. Bölüm 4); iOS kapsam dışıdır.

### 2.3 OTP uzunluğu (en kritik sürüm öncesi ayar)
Uygulamadaki kutu sayısı ile Supabase → Authentication → Sign In / Providers → Email → **Email OTP length** aynı olmalı.
- Play'deki **1.0.0 (6) ve öncesi: 8 kutu.** **main kodu (PR #41 sonrası) ve 1.0.0 (7)+: 6 kutu** (`auth_screen.dart:221` `_codeLength = 6`). OTP ekranı metni de "E-posta adresinize 6 haneli kod gönderdik" der.
- Sürüm durumu (2026-12-13): Play Alpha'da **1.0.0 (10)** ("Maç Başlat" yeniden tasarımı, kort tipi) yüklendi; **1.0.0 (11)** (engelleme, şikâyet, Kullanım Şartları — MOD) 2026-12-13'te incelemeye gönderildi; kortagel.com aynı akşam deploy edildi. Production hâlâ kilitli; sıradaki adım Dashboard'da "Apply for production". Bir sonraki yükleme en az `+12` olmalı (REL-01).
- 8 → 6 geçişi **tamamlandı** (2026-12-12): Supabase Email OTP length = 6, web (kortagel.com) aynı akşam yeniden deploy edildi. Managed publishing şu an **kapalı** (onaylanan sürüm hemen yayına çıkar). Gelecekte kod uzunluğu yine değişirse key_facts → Email'deki sırayı izle (Managed publishing'i önce aç).
- Yerel debug build (6 kutu) sunucu 8'deyken giriş yapamaz — bu beklenen; testi sunucu ayarıyla eşleşen build ile yap.
- Test sırasında hangi aşamada olduğunu sonuç tablosuna yaz.

### 2.4 Resend / e-posta limiti
- Resend 2026-12-15'ten beri **Pro: günlük limit yok, ayda 50.000 e-posta** (öncesinde ücretsiz: günde 100). Yine de gereksiz kod isteme; kod gelmezse uygulama yalnız genel hata gösterir (teşhis: Resend → Emails, Supabase → Logs → Auth).
- Supabase'te "Rate limit for sending emails" yüksek tutulmalı (~100/saat).
- Gmail ve **Outlook/Hotmail** ile en az bir kez dene; kod Gereksiz/Junk'a düşebilir (DMARC 2026-12-06'da eklendi).

### 2.5 Push için
- Android 13+: profil yüklenip ana ekran açılınca bildirim izni sorulur (`main_shell.dart:91-93`). Test için **izin ver**; reddetme senaryosu NOT-03'te.
- Push yalnız Android; web/iOS'ta yok. Uygulama öndeyken Android bildirimi gösterilmez (veri yoklamayla yenilenir).

### 2.6 Analytics / Clarity / veritabanı doğrulama yerleri
- **Firebase DebugView**: Android'de `adb shell setprop debug.firebase.analytics.app com.kortagel.app` ile debug modu; olaylar Firebase konsolu → DebugView'da görülür. Web'de Firebase anahtarı olmadığı için olay beklenmez.
- **Microsoft Clarity**: clarity.microsoft.com → proje "Korta gel" (Android). Oturumlar çekimden 30 dk – 2 saat sonra görünür.
- **Supabase** panelini **yalnız okuma/doğrulama** için kullan (SQL editor'de yalnız `SELECT`). Bu plan canlı veritabanında değişiklik gerektirmez.

### 2.7 Uygulamanın kuralları — koddan doğrulandı (2026-12-12)
Senaryolardaki beklenen sonuçlar bunlara dayanır. Biri değişmiş görünürse not et.
- **Seviye ve NTRP:** Seçilebilen 4 seviye ve başlangıç NTRP'si: Başlangıç 2.0, Orta Seviye 3.5, İleri Seviye 4.5, Uzman 5.5 (`config/profile_options.dart:14-37`). Gösterilen etiket NTRP'den türetilir ve **3 eşiklidir**: ≥4.5 "İleri Seviye", ≥3.0 "Orta Seviye", altı "Başlangıç" — Uzman (5.5) her yerde "İleri Seviye" görünür (`models/models.dart:52-56`). Seviye filtresinde ve açık maç seviyesinde "Uzman" yok. NTRP yalnız Düzenle'de seviye **değişince** sıfırlanır (`data_service.dart:994-1005`); maç sonucu NTRP'yi değiştirmez.
- **Eşleşme %:** 100 − |NTRP farkı|×40, 0–100 arası (sunucu `list_players`).
- **Rakip Bul listesi:** sunucu tarafında sayfalı (20'şer), kendin, adı boş/"New Player" ve konumu boş profiller hariç; arama ad + konumda Türkçe katlamalı (İ/I/ı, ş, ç, ğ, ö, ü) ve ülke adlarıyla **her dildeki** adla çalışır (`data/locations.dart:121-128`). Sıralama "Mesafe" = NTRP yakınlığı, "NTRP" = yüksekten düşüğe, "Galibiyet" = `win_rate`; eşitlikte sabit (id) sıra.
- **Filtre sheet'i:** yalnız seviye uygulanır; **"Mesafe" (1/3/5/10 km) hiçbir şey yapmaz** — sunucuya gönderilmez ve sheet her açılışta 5 km'ye döner (`match_screen.dart:945, 957, 1082`).
- **Maç isteği:** istek sheet'i geçmiş saati reddeder ("Geçmiş bir saat seçilemez"). Aynı oyuncuya ikinci istek yalnız aynı oturumda Rakip Bul kartından engellenir; sunucu tarafında çift istek engeli yok.
- **Sonuç kaydı:** set kutuları yalnız rakam, en çok 2 hane; SET 1 ve SET 2 dolu, rakip seçili (veya misafir telefonu ≥10 hane) ve kazanan belli olmalı (`log_result_screen.dart:110-121, 441`). Kazanan setlerden **otomatik** bulunur; setler eşitse "Ben kazandım 🏆 / Rakip kazandı" butonları çıkar. Tenis skor kuralı (6-4, tie-break vb.) **denetlenmez**. Kazanan +12, kaybeden −8 "puan" yalnız gösterimdir; rakip tarafı işareti ters görür (A +12 ise B −12).
- **Sonuç onayı / itirazı:** uygulama rakibe **bildirim yazmaz** — yalnız `matches` satırı ekler (`result_status = pending_confirmation`; misafir rakipte doğrudan `confirmed`) (`log_result_screen.dart:145-162`). "Onayla / İtiraz Et" butonlu bildirimi (tür `resultPending`) **n8n result-confirmation workflow'u** yazar (ADR-011, `tasks/todo.md`; bekleme süresi `RESULT_CONFIRM_WAIT_HOURS`). Onayla → `result_status = confirmed`, İtiraz Et → `disputed`; ikisinde de bildirim yalnız okundu yapılır, sonucu girene bildirim gitmez, itiraz çözüm akışı yoktur ve `result_status` uygulamada hiçbir yerde gösterilmez (`data_service.dart:832-845, 901-913`).
- **Açık maç (eski adı lobi):** UI'da artık "lobi" sözcüğü yok. "Maçı Aç 🎾" yalnız tarih + saat + **yazılmış bir kort adı** olunca aktif (KORT artık serbest yazılan alan, en çok 60 karakter, "Kortun adını yaz" ipucu ve şehre göre öneri listesi; ADR-022); tarih bugün…+60 gün; bugün için geçmiş bir saat "Geçmiş bir saat seçilemez" ile reddedilir (`lib/utils/past_time.dart`; aynı kural istek sheet'inde ve "Maç Başlat"ta). Kadro: organizatörün seçtiği **"KAÇ OYUNCU ARIYORSUN? (SEN HARİÇ)"** sayısı kadar kabul (1 / 2 / 3; varsayılan spora göre: Padel 3, Tenis/Badminton/Squash 1); sunucu sınırı `COALESCE(players_needed, çiftler 3 / tekler 1)` — eski sürüm maçları `format` kuralıyla çalışır (ADR-021, migration `2026-12-27_lobby_players_needed_applied.sql`, 2026-12-27 uygulandı); bekleyen istek sınırı 10 (ADR-013). Açık maçlar Rakip Bul'da değil, 2. sekme **Açık Maçlar**'da listelenir (aşağıdaki kural). Sunucu tarafı kapanış bildirimi 'Maç Kapandı' / 'Organizatör maçı kapattı…' der (`docs/migrations/2026-12-26_no_lobi_wording_applied.sql`, 2026-12-26 uygulandı).
- **Alt menü ve Açık Maçlar sekmesi:** sıra Rakip Bul · Açık Maçlar · Mesajlar · Bildirim · Profil (etiketler tek satır). "Maç Oluştur" FAB yalnız Rakip Bul (→ "Ne yapmak istersin?") ve Açık Maçlar'da (→ doğrudan "Açık Maç" formu) görünür. Açık Maçlar: "AÇTIĞIM MAÇLAR" (kendi açık maçların; hiç yoksa bölüm gizli) + "DİĞER AÇIK MAÇLAR" (Filtrele / Sıralama düğmeleri, filtreler istemci tarafında). Filtreler: Spor, Tarih (Tümü / Bugün / 7 gün içinde), Seviye ('Her seviye' maçlar her seviyede görünür), "Aranan oyuncu" (Tümü / 1 / 2 / 3); sıralama: "En yakın tarih" (varsayılan) / "En çok boş yer". Aşağı çekince yenilenir. Push'ta mesaj → Mesajlar (3. sıra), uyarı → Bildirim (4. sıra) (`push_service.dart:11-18`).
- **Bildirim filtreleri:** "Tümü / Maçlar / Diğer" (`notifications_screen.dart:14-23`). Maçlar = istek, kabul, ret, sonuç (onay bekleyen/onaylı/itirazlı), iptal; Diğer = değerlendirme, hatırlatma, yakındaki oyuncu. Mesajlar bildirim listesine düşmez. Liste en yeni 50 kayıt; rozet ayrı sayım sorgusundan (`data_service.dart:669-683`).
- **Bildirim tercihleri:** yalnız bellekte (`data_service.dart:915-931`); uygulama tamamen kapanınca varsayılana döner, aynı oturumda başka hesaba geçince de kalır, push'u ve uygulama içi bildirimleri etkilemez.
- **Hesap silme:** uygulama `delete_my_account` RPC'sini çağırır (`data_service.dart:364`); fonksiyon `docs/migrations/2026-10-31_delete_account.sql`'de ve 2026-12-12'de canlıda var olduğu doğrulandı (ADR-014 güncellendi).

---

## 3. Senaryolar

### 3.0 Hızlı duman testi (smoke) — her sürümde

≈30–40 dk; A = AND, B = W (veya ikinci telefon). Hepsi geçmeden yayınlama. Tam liste büyük sürümler içindir.

| Sıra | ID | Ne | Cihaz |
|---|---|---|---|
| 1 | REL-01 | Sürüm/`+N` Play'dekinden büyük | — |
| 2 | REL-04 | OTP uzunluğu build = Supabase | — |
| 3 | ANDR-02 | Temiz kurulum açılır (boş ekran yok) | AND |
| 4 | ANDR-01 | Firebase 403 yok | AND |
| 5 | AUTH-01 | Yeni alias'a kod gelir | AND |
| 6 | AUTH-03 | Kutu sayısı = kod uzunluğu, giriş olur | AND + W |
| 7 | AUTH-02 | Yeni kullanıcı sihirbaza gider | AND |
| 8 | SIGNUP-04 | Sihirbaz biter, profil doğru | AND |
| 9 | SIGNUP-06 | Yarım profil sihirbaza döner, listede yok | AND |
| 10 | AUTH-09 | Mevcut hesap "Başla" ile doğrudan girer | W |
| 11 | PROF-02 | Profil düzenle-kaydet | AND |
| 12 | FIND-01 | Liste yüklenir, sonda durur, tekrar yok | AND |
| 13 | FIND-08 | Türkçe harfli arama | AND |
| 14 | FLOW-01 | İstek → kabul, iki tarafta bildirim + push | AND + W |
| 15 | FLOW-03 | Sonuç kaydı, iki taraf doğru görür; onay sonrası butonlar yenilemede dönmez | AND + W |
| 16 | LOB-01 | Açık maç oluştur (Açık Maçlar sekmesine döner) | AND |
| 17 | LOB-03 | Açık maça katıl = organizatöre istek | W |
| 18 | LINK-02 | Çıkışlı davet linki önizleme | D |
| 19 | MSG-01 | Mesaj iki yönde | AND + W |
| 20 | MSG-04 | Okunmamış rozet düşer | AND + W |
| 21 | NOT-02 | Bildirim rozeti + Tümünü oku | AND |
| 22 | SESS-02 | Çıkış → başka hesap, eski veri yok | AND |
| 23 | UI-01 | 360dp açılış ekranı (de, ar) taşma yok | W |
| 24 | WEB-01 | kortagel.com açılır | D |
| 25 | WEB-02 | Reklam engelleyiciyle splash'ta takılmaz | D |

### 3.1 Kayıt, giriş, OTP, hata mesajları (AUTH)

- [ ] **AUTH-01** · P0 · Yeni kullanıcı kaydı: e-postayla kod gelir
  Ön koşul: hiç kullanılmamış `+` alias.
  Adımlar: 1) Açılış ekranı → "Başla — tamamen ücretsiz" 2) "Hesap oluştur" ekranında e-posta gir → "Kodu gönder" 3) Gelen kutusuna (Gelen + Gereksiz) bak.
  Beklenen: "E-postanı kontrol et" ekranı, "E-posta adresinize 6 haneli kod gönderdik:" + adres; kod e-postası 1–2 dk içinde gelir, gövdede kod var, link yok; e-postadaki hane sayısı = ekrandaki kutu sayısı.
  Kaynak: PR #11, #41; bugs.md "OTP emails only deliver…"
- [ ] **AUTH-02** · P0 · Doğru kodla giriş → profil sihirbazı
  Adımlar: 1) AUTH-01'in kodunu gir (son kutu dolunca kendiliğinden doğrular; ya da "Doğrula").
  Beklenen: Profil bitmemiş kullanıcı kayıt sihirbazına (/signup) gider, ana ekrana değil.
  Kaynak: ADR-012; PR #10; `auth_screen.dart:264`
- [ ] **AUTH-03** · P0 · Kod uzunluğu uyumu (AND ve W'de)
  Adımlar: 1) OTP ekranında kutuları say 2) Supabase "Email OTP length" ile karşılaştır 3) Tam uzunlukta kodu gir.
  Beklenen: Kutu sayısı = Supabase ayarı = e-postadaki kod uzunluğu (1.0.0 (7)+ ve main: 6); giriş tamamlanır; kutular 360px'te sığar.
  Kaynak: PR #41; key_facts → Email; Bölüm 2.3
- [ ] **AUTH-04** · P1 · Yanlış kod
  Adımlar: 1) Rastgele kod gir.
  Beklenen: "Geçersiz kod. Lütfen tekrar deneyin." veya "Kod geçersiz veya süresi dolmuş. Lütfen yeni kod isteyin."; ham İngilizce sunucu metni yok.
  Kaynak: PR #31, #34
- [ ] **AUTH-05** · P2 · Eski kod (yeniden gönderim sonrası)
  Adımlar: 1) "Kodu tekrar gönder" ile ikinci kodu iste 2) İlk kodu gir.
  Beklenen: "Kod geçersiz veya süresi dolmuş. Lütfen yeni kod isteyin." (kod ömrü 3600 sn; yeni kod eskisini geçersiz kılar).
  Kaynak: PR #31; key_facts → OTP
- [ ] **AUTH-06** · P1 · "Kodu tekrar gönder" sayacı ve hız sınırı
  Adımlar: 1) OTP ekranında "N saniye sonra tekrar gönder" sayacını izle 2) Sayaç bitince "Kodu tekrar gönder" 3) Kısa sürede üst üste birkaç kez iste.
  Beklenen: Sayaç bitmeden gönderilemez; hız sınırında "Çok sık denedin, biraz bekleyip tekrar dene." (Supabase'in ham "For security purposes…" metni görünmez).
  Kaynak: PR #20, #31
- [ ] **AUTH-07** · P1 · Hesabı olmayan e-postayla giriş
  Adımlar: 1) Açılış → "Zaten hesabım var" (veya üstteki "Giriş Yap") 2) "Tekrar hoş geldiniz" ekranında hiç kayıt olmamış e-posta gir → "Kodu gönder".
  Beklenen: "Bu e-posta adresine ait bir hesap bulunamadı. Geri dönüp "Başla" ile kayıt olabilirsin." — genel hata değil, kod gönderilmez.
  Kaynak: PR #20, #31
- [ ] **AUTH-08** · P2 · Geçersiz e-posta biçimi
  Adımlar: 1) `abc` ve `abc@` gir → "Kodu gönder".
  Beklenen: "Lütfen geçerli bir e-posta adresi girin."
  Kaynak: PR #31
- [ ] **AUTH-09** · P0 · Mevcut hesapla "Başla"
  Adımlar: 1) Profili tamamlanmış hesabın e-postasıyla "Başla — tamamen ücretsiz" yolundan kod al, doğrula.
  Beklenen: Sihirbaz açılmaz, doğrudan ana ekran (Rakip Bul). (Analytics: ANA-02.)
  Kaynak: ADR-012; PR #10
- [ ] **AUTH-10** · P1 · Klavye açıkken OTP ekranı (AND, 360dp)
  Adımlar: 1) OTP ekranında sayı klavyesini aç.
  Beklenen: "RenderFlex overflowed" şeridi yok; ekran kaydırılabilir, "Doğrula" erişilebilir.
  Kaynak: bugs.md "OTP Screen Overflows…"
- [ ] **AUTH-11** · P1 · Giriş korumaları (W)
  Adımlar: 1) Çıkışlıyken adres çubuğuna `/home` yaz 2) Girişliyken `/landing`, `/auth/email`, `/signup` yaz.
  Beklenen: Çıkışlıyken açılışa atılır; girişliyken (profil tamamsa) ana ekrana döner.
  Kaynak: CLAUDE.md (GoRouter redirect)
- [ ] **AUTH-12** · P0 (yalnız OTP geçiş sürümünde) · Eski build + yeni sunucu ayarı
  Ön koşul: Supabase 6'ya çevrildi; bir cihazda hâlâ 1.0.0 (6) (8 kutu) kurulu.
  Adımlar: 1) Eski build'de kod iste 2) Play'den güncelle 3) Yeni build'de "Kodu tekrar gönder" ile yeni kod al.
  Beklenen: 1) 6 haneli kod gelir, 8 kutu dolmaz → eski build'de giriş yapılamaz (beklenen; sürüm notu "güncelleyin" der). 3) Yeni build 6 kutu gösterir, taze kodla giriş olur. Flip'ten önce gönderilmiş 8 haneli kod yeni build'de çalışmaz.
  Kaynak: key_facts → OTP length; `docs/release_notes/1.0.0-7.txt`
- [ ] **AUTH-13** · P1 · Web'de giriş (kortagel.com)
  Adımlar: 1) kortagel.com'da mevcut hesapla giriş yap.
  Beklenen: Kodla giriş tamamlanır; kod e-postası link içermez. (Supabase Redirect URL'lerinde kortagel.com ve rallymatch.web.app tanımlı olmalı — REL-12.)
  Kaynak: PR #5, #8; key_facts → Web hosting

### 3.2 Profil oluşturma sihirbazı ve yarım profil kuralı (SIGNUP)

- [ ] **SIGNUP-01** · P0 · Ad + soyad zorunlu
  Adımlar: 1) AD SOYAD alanına tek kelime ("Ali") yaz 2) "- -" yaz 3) "Ali Veli" yaz.
  Beklenen: 1–2'de "Adını ve soyadını birlikte yaz" hatası, "Devam" pasif; 3'te hata kaybolur, "Devam" aktif (konum da seçiliyse).
  Kaynak: PR #24, #31
- [ ] **SIGNUP-02** · P1 · Türkçe harfli isim
  Adımlar: 1) "İpek Çağlar Öztürk" gibi İ/Ç/Ğ/Ö içeren üç kelimeli isim gir, kaydı bitir.
  Beklenen: Kabul edilir; profilde ve başka hesabın Rakip Bul kartında doğru; avatar baş harfleri doğru (ilk iki kelime).
  Kaynak: PR #34; bugs.md "initials NOT NULL"
- [ ] **SIGNUP-11** · P2 · Ad soyad en çok 50 karakter
  Adımlar: 1) AD SOYAD alanına 50'den uzun bir isim yaz (ya da yapıştır), örn. "Ayşe" + uzun bir soyad 2) Kaydı bitir.
  Beklenen: 1) Alan 50 karakterde durur, fazlası yazılmaz; Türkçe harfler (ş, ğ, İ) birer karakter sayılır, harf yarıda kesilmez. Sayaç gösterilmez. 2) Profilde ve Rakip Bul kartında isim taşmadan görünür.
  Kaynak: PR #67 (`kNameMaxLength`, `lib/utils/name_input.dart`). Web'de 2026-12-27'den beri; Play'de 1.0.0 (13) ile.
- [ ] **SIGNUP-03** · P2 · İsim alanı ipucu ve klavye
  Beklenen: İpucu "örn. Ayşe Yılmaz"; klavyede "bitti/done" eylemi.
  Kaynak: PR #25, #32
- [ ] **SIGNUP-04** · P0 · Sihirbaz adımları ve kayıt
  Adımlar: 1) "Kendinizden bahsedin": AD SOYAD + KONUM (Ülke → İl → İlçe) → "Devam" 2) "Hangi sporları oynuyorsunuz?" 3) "Seviyeniz nedir?" (Başlangıç / Orta Seviye / İleri Seviye / Uzman) 4) "Genellikle ne zaman müsaitsiniz?" GÜNLER + GÜNÜN SAATİ 5) "Bitir — Oynayalım 🎾".
  Beklenen: Ana ekrana girilir; Profil sekmesi ad, konum, "🎾 NTRP x.x — <seviye>" ve müsaitlik özetini gösterir; başka hesap Rakip Bul'da bu oyuncuyu bulur.
  Kaynak: bugs.md "New Signups Create No Profile Row"
- [ ] **SIGNUP-05** · P0 · Kayıt başarısızsa içeri alınmamalı
  Adımlar: 1) Son adımda uçak moduna geç 2) "Bitir — Oynayalım 🎾" 3) Ağı aç, tekrar bas.
  Beklenen: 2) "Profilin kaydedilemedi, tekrar dene", sihirbazda kalınır. 3) Kayıt olur, ana ekran açılır.
  Kaynak: bugs.md 2026-10-03; ADR-012
- [ ] **SIGNUP-06** · P0 · Yarım profil (ProfileGate)
  Ön koşul: yeni alias ile OTP doğrula, sihirbazı bitirmeden uygulamayı kapat.
  Adımlar: 1) Uygulamayı tekrar aç 2) Başka hesapla Rakip Bul'da ara.
  Beklenen: 1) Yeniden sihirbaza yönlendirilir. 2) Bu hesap ("New Player" veya boş ad) listede ve sayıda yok.
  Kaynak: ADR-012; PR #29; `list_players` filtresi
- [ ] **SIGNUP-07** · P1 · Yarım hesap sihirbazı bitirince listede görünür
  Adımlar: 1) SIGNUP-06 hesabıyla sihirbazı tamamla 2) Başka hesapta Rakip Bul'u aşağı çekip yenile / sekmeye dön.
  Beklenen: Gerçek adıyla listede; başlıktaki toplam 1 artar.
  Kaynak: PR #29
- [ ] **SIGNUP-08** · P1 · Seviye → başlangıç NTRP ve etiket
  Adımlar: 1) Sihirbazda veya Düzenle'de sırayla dört seviyeyi seç, kaydet 2) Her seferinde Profil'deki NTRP satırına bak.
  Beklenen: "NTRP 2.0 — Başlangıç", "NTRP 3.5 — Orta Seviye", "NTRP 4.5 — İleri Seviye", Uzman → "NTRP 5.5 — İleri Seviye" (Uzman ayrı etiket göstermez — bilinen).
  Kaynak: `profile_options.dart:32-37`; `models.dart:52-56`
- [ ] **SIGNUP-09** · P2 · Onboarding turu
  Adımlar: 1) İlk girişte Rakip Bul, Açık Maçlar, Mesajlar, Bildirim, Profil sekmelerine geç 2) Uygulamayı kapat-aç.
  Beklenen: Her sekmede bir kez tur kartı ve "Anladım!"; Açık Maçlar kartında "Oyuncu arayan maçları gör, tek dokunuşla katılma isteği gönder." ve "Kendi maçını aç; oyuncular katılmak için istek göndersin."; kapatınca bir daha çıkmaz.
  Kaynak: ADR-007; `main_shell.dart:40-45` (`onboarding_seen_v2`)
- [ ] **SIGNUP-10** · P1 · Mevcut kullanıcı yalnız yeni sekmenin turunu görür
  Ön koşul: eski sürümde dört sekmenin turunu çoktan kapatmış hesap/cihaz (`onboarding_seen_v2` = 0–3).
  Adımlar: 1) Yeni build'e güncelle, aç 2) Rakip Bul, Mesajlar, Bildirim, Profil'e geç 3) Açık Maçlar sekmesine geç, "Anladım!" 4) Uygulamayı kapat-aç, Açık Maçlar'a tekrar geç.
  Beklenen: 2) Eski sekmelerde tur çıkmaz. 3) Yalnız Açık Maçlar'da tur kartı çıkar. 4) Bir daha çıkmaz.
  Kaynak: `main_shell.dart:45` (`_seenIds = ['0','4','1','2','3']`); `onboarding_overlay.dart`

### 3.3 Profil görüntüleme ve düzenleme (PROF)

- [ ] **PROF-01** · P1 · Profil sekmesi gerçek kullanıcıyı gösterir
  Beklenen: Kendi adın, baş harflerin, konumun, NTRP satırın; geliştiricinin adı gibi sabit/sahte veri yok; GALİBİYET / MAĞLUBIYET / OYNANDI / PUAN gerçek sonuçlardan (yeni hesapta 0).
  Kaynak: PR #3; bugs.md 2026-10-03
- [ ] **PROF-02** · P0 · Profili düzenle: kaydet ve görün
  Adımlar: 1) "Profili Düzenle" 2) HAKKIMDA ve MÜSAİT GÜNLER'i değiştir 3) "Kaydet" 4) Profil sekmesine dön.
  Beklenen: "Profil güncellendi"; biyografi (en çok 3 satır) ve "Müsaitlik" özeti (ör. "Pzt, Çar · Akşam") güncellenir; "Profilini tamamla · %N tamamlandı · Eksik: …" banner'ı gerçek veriden hesaplanır, eksik kalmayınca kaybolur.
  Kaynak: bugs.md "Profile Not Editable…", "Profile Screen Didn't Show…"
- [ ] **PROF-03** · P1 · Ad-soyad Düzenle'de de zorunlu
  Adımlar: 1) Adı tek kelime yap 2) Alanı yalnız boşluk yap 3) Üç kelime yap 4) Sonuna yazarak adı 50 karakterin üstüne çıkarmayı dene.
  Beklenen: 1) "Adını ve soyadını birlikte yaz", Kaydet pasif. 2) Kaydet pasif (hata metni yok). 3) Kaydet aktif. 4) Alan 50 karakterde durur (SIGNUP-11 ile aynı kural). Kayıtlı adı tek kelime olan eski kullanıcıda hata ekran açılır açılmaz görünür. 50'den uzun kayıtlı ad açılışta kesilmez ve Kaydet engellenmez, ama alana yapılan ilk düzenlemede (tek harf silmek dahil) ad 50 karaktere kısalır (2026-12-27'de 50'yi aşan kayıtlı ad yok, en uzunu 16).
  Kaynak: PR #31, #34, #67
- [ ] **PROF-04** · P0 · Seviye değişimi NTRP'yi sıfırlar; diğer alanlar sıfırlamaz
  Adımlar: 1) Yalnız biyografiyi değiştir, kaydet; NTRP'ye bak 2) Seviyeyi değiştir (Orta Seviye → İleri Seviye), kaydet; bak.
  Beklenen: 1) NTRP aynı. 2) NTRP 4.5, etiket "İleri Seviye"; başka hesabın kartında da güncel.
  Kaynak: `data_service.dart:994-1005`; key_facts → NTRP
- [ ] **PROF-05** · P1 · Maç sonucu NTRP'yi değiştirmez
  Adımlar: 1) NTRP'yi not al 2) FLOW-03'ü yap 3) Tekrar bak.
  Beklenen: NTRP değişmez (+12/−8 yalnız "puan" olarak Sonuçlarım'da). Değişirse hata.
  Kaynak: key_facts → NTRP
- [ ] **PROF-06** · P1 · Kayıt hatasında sessiz başarı olmamalı
  Adımlar: 1) Düzenle'yi aç, ağı kes, "Kaydet".
  Beklenen: "Profil kaydedilemedi. Lütfen tekrar deneyin."; "Profil güncellendi" görünmez. (Profil satırı hiç yoksa 0 satır güncellemesi hata sayılmaz — bugs.md'de açık.)
  Kaynak: bugs.md "Profile Not Editable…" (Open notu)
- [ ] **PROF-07** · P1 · Başka oyuncunun profili
  Adımlar: 1) Rakip Bul'da bir test hesabının kartına dokun.
  Beklenen: Ad, konum, NTRP, seviye rozeti, MÜSAİTLİK açılır; "Maç İste" istek sheet'ini, mesaj butonu sohbeti açar.
  Kaynak: bugs.md "Player Names Not Clickable…"
- [ ] **PROF-08** · P2 · "Merkez" ilçesi gösterimi
  Adımlar: 1) Konumu Adıyaman → Merkez yap.
  Beklenen: Kart, profil, harita kartında "Adıyaman" yazar ("Merkez, Adıyaman" değil); kayıtlı değer ve arama değişmez.
  Kaynak: PR #32
- [ ] **PROF-09** · P2 · Statik demo veriler (bilinen)
  Adımlar: 1) Yeni hesapta Profil → "İtibar" ve "Başarılar" satırlarına ve ekranlarına bak.
  Beklenen (bilinen): Alt yazılar herkes için sabit — "4.9 puan · 4 değerlendirme", "18 üzerinden 12 kazanıldı"; ekranlar demo veri. Hata açma; mağaza öncesi not et. İstatistik kutuları (GALİBİYET vb.) ise gerçek olmalı.
  Kaynak: bugs.md 2026-10-03 batch ("Still open"); `app_tr.arb` `reputationSub`, `achievementsSub`
- [ ] **PROF-10** · P2 · Bildirim tercihleri (bellekte)
  Adımlar: 1) Profil → Bildirimler → bir anahtarı kapat, kaydet 2) Ekrandan çık-gir 3) Uygulamayı tamamen kapat-aç.
  Beklenen (koda göre): 2) değer korunur. 3) varsayılana döner. Anahtarlar push'u ve Bildirim sekmesini etkilemez.
  Kaynak: `data_service.dart:915-931`

### 3.4 Konum seçici (TR il/ilçe, yurt dışı, KKTC) ve harita (LOC)

- [ ] **LOC-01** · P0 · Türkiye: il → ilçe
  Adımlar: 1) Ülke = Türkiye 2) İl'de ara ve seç 3) İlçe'de ara ve seç.
  Beklenen: Kaydedilen biçim "<İlçe>, <İl>" (ör. "Pendik, İstanbul"); arama sheet'i açılınca klavye açılır; il değişince ilçe temizlenir.
  Kaynak: PR #25, #32; `location_picker.dart:86-91`
- [ ] **LOC-02** · P1 · Arama Türkçe harf ve büyük/küçük harf duyarsız
  Adımlar: 1) İl'de "istanbul", "ISTANBUL", "İSTANBUL", "izmir", "sanliurfa" 2) İlçe'de "uskudar", "cankaya".
  Beklenen: Hepsi doğru kaydı bulur.
  Kaynak: PR #25, #37
- [ ] **LOC-03** · P2 · İlçe aramasında mahalle
  Adımlar: 1) İlçe'de "Kurtköy" yaz.
  Beklenen: Sonuç yok; "Mahalle değil, ilçe seçin (örn. Kurtköy → Pendik)".
  Kaynak: PR #25
- [ ] **LOC-04** · P0 · Yurt dışı: ülke → şehir
  Adımlar: 1) Ülke'de "azerbaycan" / "azerbaijan" / "AZ" ara, seç 2) Şehir'de "Baku" seç.
  Beklenen: Ülke araması her dildeki adla ve ISO koduyla bulur; il/ilçe yerine Şehir alanı; kayıt "Baku, AZ"; profilde ülke adı seçili dilde.
  Kaynak: PR #37; `location_picker.dart:51-56`
- [ ] **LOC-05** · P2 · Şehir aramasında yerel yazım / takma ad
  Adımlar: 1) Almanya'da "münchen" ve "munich" 2) Avusturya'da "wien" ve "vienna".
  Beklenen: İkisi de aynı şehri bulur.
  Kaynak: PR #37
- [ ] **LOC-06** · P2 · Listede olmayan şehir; Latin dışı arama
  Adımlar: 1) Olmayan bir şehir yaz 2) "Москва" / "دبي" yaz.
  Beklenen: 1) "Şehriniz listede yoksa en yakın büyük şehri seçin". 2) Sonuç yok — bilinen (Bölüm 4).
  Kaynak: PR #37; issues.md
- [ ] **LOC-07** · P1 · KKTC ayrı giriş
  Adımlar: 1) Ülke = KKTC; Girne, Lefkoşa, Gazimağusa, Güzelyurt, İskele, Lefke'yi ara 2) Ülke = Kıbrıs (CY); aynı şehirleri ara.
  Beklenen: KKTC'de Türkçe adlarla gelir, kayıt "Girne, KKTC"; CY listesinde yoklar.
  Kaynak: PR #37
- [ ] **LOC-08** · P1 · Ülke değiştirince önceki seçim temizlenir
  Adımlar: 1) Türkiye + il + ilçe seç 2) Ülkeyi Almanya yap 3) Şehir seçmeden kaydetmeyi dene 4) Ülkeyi yine Almanya seç.
  Beklenen (koda göre): 2) İl/ilçe kaybolur, boş Şehir alanı çıkar; konum boşa düşer. 3) "Devam"/"Kaydet" pasif. 4) Aynı ülke tekrar seçilince değişiklik olmaz.
  Kaynak: `location_picker.dart:71-79`
- [ ] **LOC-09** · P1 · Eski serbest metin konum
  Ön koşul: konumu eski biçimde (ör. yalnız "Pendik") olan bir test hesabı varsa; yoksa "denenmedi".
  Adımlar: 1) Profil → Düzenle'yi aç.
  Beklenen: Konum boş görünür; ilçe/şehir seçilene kadar Kaydet pasif. Ayrıştırılamayan oyuncu haritada marker'sız.
  Kaynak: PR #25, #27
- [ ] **LOC-10** · P0 · Harita "Ben" işareti profil konumunda
  Adımlar: 1) "Pendik, İstanbul" konumlu hesapla Rakip Bul → "{n} YAKINDA OYUNCU" başlığındaki "Harita" 2) Konumu "Kadıköy, İstanbul" yap, tekrar aç 3) "Baku, AZ" yap, aç.
  Beklenen: "Ben" işareti ve ilk merkez her seferinde profil konumunda (sabit Beşiktaş değil); konum çözülemezse marker yok ve konum butonu pasif.
  Kaynak: PR #27, #37
- [ ] **LOC-11** · P2 · Harita oyuncuları, atıf, sayfa yaşamı
  Adımlar: 1) Haritayı aç; oyuncu işaretine dokun 2) Sağ-alt köşe 3) Birkaç kez çık-gir.
  Beklenen: İlk sayfadaki (en çok 20) oyuncuların işaretleri; oyuncu kartında seviye rozeti + "Maç İste"; "© OpenStreetMap contributors" atfı; kasma/çökme yok.
  Kaynak: PR #27, #44
- [ ] **LOC-12** · P2 · "Merkez" ilçelerinde harita
  Beklenen: "Merkez, <il>" konumlu hesapta işaret il merkezine yakın.
  Kaynak: PR #27
- [ ] **LOC-13** · P2 · RTL'de konum seçici ve harita kartı
  Adımlar: 1) Dil = العربية 2) Konum seçiciyi ve haritadaki oyuncu kartını aç.
  Beklenen: Yerleşim sağdan sola, taşma yok. (Harita kartı RTL'de cihazda hiç görülmedi — göz kontrolü.)
  Kaynak: issues.md (#37 açık madde 6)

### 3.5 Rakip Bul listesi: sayfalama, sıralama, filtre, arama (FIND)

> Canlıda ~19 tamamlanmış profil var (PR #44). Toplam 20'yi geçmiyorsa ikinci sayfa görülemez — FIND-01'in sayfalama kısmına "denenmedi (yetersiz veri)" yaz.

- [ ] **FIND-01** · P0 · Liste yüklenir, sonda durur
  Adımlar: 1) Rakip Bul'u aç 2) Listenin sonuna kadar kaydır, birkaç kez daha kaydırmayı dene.
  Beklenen: İlk yüklemede en çok 20 kart; >20 ise sona yaklaşınca altta yükleme göstergesi ve yeni kartlar; liste bitince gösterge kaybolur ve yeni istek yapılmaz; aynı oyuncu iki kez yok.
  Kaynak: PR #44; `match_screen.dart:263`
- [ ] **FIND-02** · P0 · Başlıktaki toplam
  Adımlar: 1) "{n} YAKINDA OYUNCU" sayısını oku 2) Filtre/arama uygula, tekrar oku.
  Beklenen: Sayı filtreye/aramaya uyan **toplam**dır (yüklenen kart sayısı değil); sen ve yarım profiller dahil değil.
  Kaynak: PR #44; PR #29
- [ ] **FIND-03** · P1 · Varsayılan sıralama "Mesafe" = NTRP yakınlığı
  Adımlar: 1) "Sıralama" → "Mesafe" seçili 2) Kartlardaki EŞLEŞME %'lerine bak 3) Birkaç kez yenile.
  Beklenen: En yüksek eşleşme üstte (konuma göre değil — bilinen ad karışıklığı); eşitlerde sıra yenilemede değişmez.
  Kaynak: PR #44; todo.md
- [ ] **FIND-04** · P1 · Sıralama: NTRP ve Galibiyet
  Adımlar: 1) "Sıralama" → "NTRP" → "Uygula" 2) "Galibiyet" → "Uygula".
  Beklenen: NTRP'de yüksekten düşüğe; Galibiyet'te galibiyet oranına göre (kimsede oran yoksa sıra sabit id sırasıdır — rastgele görünebilir); değişince liste başa döner, sayfalama sıfırlanır; Sıralama butonu "Mesafe" dışında aktif görünür.
  Kaynak: PR #44
- [ ] **FIND-05** · P2 · Eşleşme yüzdesi formülü
  Beklenen: % = 100 − |fark|×40. 3.5↔3.5 = 100, 3.5↔4.5 = 60, 2.0↔5.5 = 0. Çok oyuncunun aynı % alması normal (NTRP 4 değerli).
  Kaynak: ADR-009
- [ ] **FIND-06** · P1 · Seviye filtresi
  Adımlar: 1) "Filtre" → SEVİYE: Başlangıç → "Uygula" 2) Orta Seviye, İleri Seviye, Tümü için tekrarla.
  Beklenen: Başlangıç NTRP <3.0, Orta Seviye 3.0–4.4, İleri Seviye ≥4.5 (Uzman 5.5 dahil; "Uzman" seçeneği yok); toplam ve kartlar tutarlı; Tümü dışında Filtre butonu aktif.
  Kaynak: PR #44; `models.dart:60-66`
- [ ] **FIND-07** · P1 · Filtre sıfırlama ve "Mesafe" seçeneği
  Adımlar: 1) Filtrede İleri Seviye uygula 2) Sheet'i aç → "Temizle" → kapat ("Uygula"ya basmadan) 3) Tekrar aç → "Temizle" → "Uygula" 4) MESAFE'de 1 km, sonra 10 km seç, "Uygula".
  Beklenen: 2) Liste değişmez (Temizle yalnız sheet'i sıfırlar). 3) Liste "Tümü"ne döner, toplam eski hâline gelir. 4) Liste ve toplam **değişmez**; sheet yeniden açılınca 5 km görünür — bilinen (Bölüm 4).
  Kaynak: `match_screen.dart:945-997, 1082`
- [ ] **FIND-08** · P0 · Arama: ad ve konum, Türkçe harfler
  Adımlar: 1) "İsim veya konum ara…" kutusuna "istanbul", "ISTANBUL", "İstanbul" 2) Test hesabının adının parçası, harf büyüklüğü farklı (ör. "ipek" → "İpek") 3) Aksansız yazım ("cagla" → "Çağla", "isik" → "Işık").
  Beklenen: 1'deki üçü aynı sonuç ve toplam; ad ve konumda arar; aksansız yazım Türkçe harfli adı bulur.
  Kaynak: PR #44 (`fold_tr`)
- [ ] **FIND-09** · P1 · Arama: ülke adı (her dilde)
  Adımlar: 1) Türkçe arayüzde "azerbaijan", "azerbaycan", "aserbaidschan" ara 2) Dili İngilizce yap, "azerbaycan" ara.
  Beklenen: Hepsi "Baku, AZ" konumlu oyuncuları bulur — ülke adı arama dilinden bağımsız, tüm dillerdeki adlarla eşleşir.
  Kaynak: PR #44; `data/locations.dart:121-128`
- [ ] **FIND-10** · P1 · Arama gecikmesi, boş sonuç, temizleme
  Adımlar: 1) Hızlıca bir kelime yaz 2) Hiç eşleşmeyen bir kelime yaz 3) Kutudaki X ile temizle.
  Beklenen: Yazmayı bırakınca ~300 ms sonra tek arama; eşleşme yoksa kart yok ve başlık "0 YAKINDA OYUNCU" (ayrı boş-durum metni yok); X ile tam liste ve eski toplam geri gelir, liste başa döner.
  Kaynak: PR #44; `match_screen.dart:97-105`
- [ ] **FIND-11** · P1 · Arama + filtre + sıralama birlikte
  Adımlar: 1) İleri Seviye filtresi + "istanbul" araması + "NTRP" sıralaması 2) Biri değişince listeye bak.
  Beklenen: Sonuçlar üç koşula birden uyar; herhangi biri değişince liste baştan yüklenir; tekrar/kayıp kart yok.
  Kaynak: PR #44
- [ ] **FIND-12** · P0 · Sayfalama durumu arka plan yenilemesinde bozulmaz
  Adımlar: 1) Listeyi aşağı kaydır (varsa 2. sayfaya) 2) 15 sn bekle 3) Başka sekmeye geçip dön.
  Beklenen: Liste başa sıçramaz, yüklenen sayfalar ve arama/filtre kaybolmaz; kartlar yeniden animasyonla girmez.
  Kaynak: PR #44
- [ ] **FIND-13** · P1 · Rakip seçiciler arama yapar
  Adımlar: 1) Profil → "Sonuç Kaydet" → RAKİP alanı 2) Rakip Bul → "Maç Oluştur" → "Maç Başlat" → RAKİP SEÇ.
  Beklenen: Herkesi listelemez; arama kutusu + ilk sayfa; yazınca arar; seçilen rakip arama sonucunda olmasa da listede kalır. Sonuç Kaydet'te rakip boş gelir, etiket "RAKİP SEÇ"; rakip ya da geçerli misafir seçilmeden Kaydet pasif.
  Kaynak: PR #44; `log_result_screen.dart:45-64`
- [ ] **FIND-14** · P1 · Listeye kendin ve yarım profiller girmez
  Adımlar: 1) Kendi adını ara 2) Bilinen yarım hesabı ara.
  Beklenen: İkisi de sonuç vermez.
  Kaynak: PR #29, #44
- [ ] **FIND-15** · P1 · Rakip Bul üstündeki kısayollar
  Adımlar: 1) Çan ikonu 2) Avatar 3) YAKLAŞAN MAÇLAR → "Tümünü gör" ve bir maç kartı 4) "{n} YAKINDA OYUNCU" → "Harita" 5) Sayfayı kaydırıp açık maç şeridi / "Lobi Oluştur" bağlantısı ara 6) "Maç Oluştur" (FAB; yalnız Rakip Bul ve Açık Maçlar sekmelerinde).
  Beklenen: 1) Bildirimler, geri butonuyla. 2) Profil. 3) "Maçlar" ekranı (Yaklaşan / Geçmiş); kart maç detay sheet'ini açar. 4) Harita. 5) Rakip Bul'da açık maç şeridi, "AÇIK LOBİLER" başlığı ve "Lobi Oluştur" bağlantısı **yok** (açık maçlar Açık Maçlar sekmesinde — LOB-14). 6) "Ne yapmak istersin?" → "Maç Başlat" (gerçek istek gönderir, REQ-01) ve "Açık Maç Yayınla" ("Açık Maç" formu). Mesajlar, Bildirim, Profil sekmelerinde FAB yok. Yalnız snackbar gösterip kayıt yapmayan buton yok.
  Kaynak: PR #2; bugs.md 2026-09-27 & 2026-10-03; `match_screen.dart`, `main_shell.dart:176-196`

### 3.6 İki hesaplı uçtan uca akış: istek → yanıt → sonuç (FLOW)

> Bu bölüm iki hesaplı ana akışın tek yazımıdır. A = AND (telefon), B = ikinci telefon (push için) ya da W. DebugView açıksa olayları da kontrol et (ANA-03).

- [ ] **FLOW-01** · P0 · Maç isteği → kabul
  Adımlar:
  1) A: Rakip Bul → B'nin kartında "İste" → Format, Tarih & Saat (gelecekte), "Kort adı" (yaz ya da öneriden seç) → "İstek Gönder 🎾".
  2) B: uygulama **arka planda** (telefonda). 
  3) B: uygulamayı aç → Bildirim sekmesi (veya 2'deki push'a dokun).
  4) B: Profil → MAÇLARIM → "Bekleyen" → karta dokun.
  5) B: Bildirim sekmesinde "Kabul Et"; sonra listeyi aşağı çekip yenile.
  6) A: Bildirim sekmesi; Profil → MAÇLARIM; Rakip Bul → YAKLAŞAN MAÇLAR.
  Beklenen:
  1) A: buton "İstek Gönderildi ✓", ~1 sn sonra sheet kapanır, "<B adı> oyuncusuna maç isteği gönderildi!"; A'nın Bekleyen sekmesinde "Yanıt bekleniyor".
  2) B'nin telefonuna push "Yeni Maç İsteği" (beyaz tenis topu ikonu) ≤ ~15 sn.
  3) Push'a dokununca Bildirim sekmesi açılır; satır "<A adı> sizinle <kort> için maç yapmak istiyor.", "Reddet / Kabul Et"; alt menü ve başlık rozeti +1. Uygulama açıkken bekliyorsan yeni satır ≤10–15 sn'de yeniden giriş gerektirmeden gelir.
  4) Kartta "Sana gelen istek"; detay sheet'inde "Kabul veya Reddet için Bildirimler sekmesine bak."
  5) Butonlar hemen kaybolur; başlık "Maç Kabul Edildi"; yenilemede butonlar geri gelmez.
  6) A'ya push + bildirim "Maç İsteğin Kabul Edildi" ("<B adı> <kort> maçını kabul etti. 🎾"); maç iki tarafta Yaklaşan'da, detayda "Onaylandı"; "<ad> ile mesajlaş" sohbeti açar.
  Kaynak: bugs.md "Match Requests Never Reach…"; PR #13; `data_service.dart:848-898, 1216-1270`
- [ ] **FLOW-02** · P0 · Maç isteği → ret
  Adımlar: 1) A, B'ye yeni bir istek gönderir 2) B "Reddet" 3) A tarafına bak.
  Beklenen: B'de başlık "Maç Reddedildi", butonlar gider; A'ya push + "Maç İsteğin Reddedildi" ("<B adı> <kort> maç isteğini reddetti."); maç iki tarafta Bekleyen/Yaklaşan'dan kalkar ("İptal Edildi").
  Kaynak: PR #13
- [ ] **FLOW-03** · P0 · Sonuç kaydı → onay
  Ön koşul: n8n result-confirmation workflow'unun canlıda çalışıp çalışmadığını bil (Bölüm 4).
  Adımlar:
  1) A: Profil → "Sonuç Kaydet" (ya da "Skorunu Yükle") → RAKİP'te B'yi ara ve seç → SET 1: 6–4, SET 2: 6–3 → "Sonucu Kaydet".
  2) A: kart ekranı, sonra Profil → "Sonuçlarım".
  3) B: Profil → "Sonuçlarım".
  4) B: Bildirim sekmesinde onay bildirimini bekle.
  5) B: "Onayla"; ardından listeyi aşağı çekip yenile.
  Beklenen:
  1) KAZANAN kendiliğinden "Bu maçı kazandınız!"; kayıt olur.
  2) "Maç Sonucu" kartı "Zafer 🏆"; Sonuçlarım'da "Kazandı", 6–4, 6–3, "+12 puan"; NTRP değişmez.
  3) B'de aynı maç "Kaybetti", setler B bakışından (4–6, 3–6), "-12 puan".
  4) "Onayla / İtiraz Et" butonlu bildirim (+push). **Bu bildirimi uygulama değil n8n yazar** ve gecikmeli gelebilir. Hiç gelmezse: n8n çalışmıyordur → "kaldı" yaz, sürümü engelleyip engellemeyeceğine karar ver (uygulama kodu bu adımı üretmez).
  5) Bildirim hemen kalkar; yenileyince "Sonuç Onaylandı" başlığıyla, okunmuş ve butonsuz geri gelir. `result_confirmed` olayı; Supabase'de (SELECT) `matches.result_status = 'confirmed'`. A'ya bildirim **gitmez**; uygulamada onay durumu hiçbir yerde görünmez.
  Kaynak: `log_result_screen.dart:76-189`; `data_service.dart:832-866`; `models.dart:157-182, 284-285`; ADR-011
- [ ] **FLOW-04** · P1 · Sonuç kaydı → itiraz
  Adımlar: 1) A yeni bir sonuç kaydeder (B rakip) 2) B onay bildiriminde "İtiraz Et".
  Beklenen: Bildirim hemen kalkar; yenileyince "Sonuca İtiraz Edildi" başlığıyla, okunmuş ve butonsuz geri gelir. `result_disputed` olayı; Supabase'de `result_status = 'disputed'`. A'ya bildirim gitmez; sonuç **iki tarafın Sonuçlarım'ında ve istatistiklerinde kalır**; itiraz çözüm akışı yok (bilinen).
  Kaynak: `data_service.dart:926-936`

### 3.7 Maç isteği: kenar durumlar (REQ)

- [ ] **REQ-01** · P0 · Her giriş noktası gerçek istek gönderir
  Adımlar: A'dan B'ye (farklı zaman/kortla) şu yollardan birer istek: 1) Rakip Bul kartı "İste" 2) Oyuncu profili "Maç İste" 3) Sohbet ekranındaki raket ikonu 4) Harita oyuncu kartı "Maç İste" 5) "Maç Oluştur" → "Maç Başlat" → RAKİP SEÇ → "Maç İsteği Gönder 🎾".
  Beklenen: 1–4 aynı istek sheet'ini açar; beşi de B'de ayrı "Yeni Maç İsteği" bildirimi oluşturur. (Test sonrası B'de reddet.)
  Kaynak: bugs.md "Match Requests Never Reach…"; `doubles_organise_screen.dart:100`
- [ ] **REQ-02** · P1 · İstek sheet'inde geçmiş saat
  Adımlar: 1) Tarih & Saat'te bugün, geçmiş bir saat seç.
  Beklenen: "Geçmiş bir saat seçilemez", saat kabul edilmez.
  Kaynak: `match_request_sheet.dart:101-104`
- [ ] **REQ-03** · P2 · "Maç Başlat" ekranında geçmiş saat
  Adımlar: 1) "Maç Başlat"ta bugün + geçmiş bir saat seç, gönder.
  Beklenen: "Geçmiş bir saat seçilemez" uyarısı; istek gönderilmez. İleri bir saatle gönderim normal çalışır.
  Kaynak: `doubles_organise_screen.dart`, `lib/utils/past_time.dart`
- [ ] **REQ-04** · P1 · Çift istek
  Adımlar: 1) Rakip Bul kartından B'ye istek gönder 2) Aynı karttan "İste"yi tekrar aç 3) Uygulamayı kapat-aç, aynı karttan tekrar dene.
  Beklenen (koda göre): 2) Sheet "İstek Gönderildi ✓" ve pasif. 3) Yeniden gönderilebilir; sunucuda engel yok — bilinen. Profil/sohbet/harita girişleri de 2'deki engeli görmez.
  Kaynak: bugs.md "Request Sheet… Duplicate Requests"; `match_screen.dart:387`
- [ ] **REQ-05** · P1 · Kabul Et'e çift dokunma
  Adımlar: 1) B'de "Kabul Et"e art arda iki kez hızlı dokun.
  Beklenen: İlk dokunuşta butonlar gizlenir; "İşlem başarısız" görünmez; A'ya tek kabul bildirimi.
  Kaynak: PR #13; `notifications_screen.dart:118-139`
- [ ] **REQ-06** · P1 · Bayat Kabul butonu
  Adımlar: 1) B aynı hesapla iki cihazda Bildirim'i açar 2) Birinde "Kabul Et" 3) Diğerinde, yenilenmeden (≤10 sn) "Reddet".
  Beklenen: "İşlem başarısız: Maç durumu güncellenemedi (yetki yok)"; butonlar yenilemede kalkar; kabul edilmiş maç iptale dönmez.
  Kaynak: `data_service.dart:853-870`
- [ ] **REQ-07** · P1 · MAÇLARIM sekmeleri ve detay sheet'i
  Adımlar: 1) Profil → MAÇLARIM: "Yaklaşan (n)", "Geçmiş (n)", "Bekleyen (n)" 2) Rakip Bul → "Tümünü gör" ("Maçlar": Yaklaşan / Geçmiş) 3) Kartlara dokun.
  Beklenen: Bekleyen'de gelen istekler "Sana gelen istek", gönderdiklerin "Yanıt bekleniyor"; Yaklaşan'da yalnız gelecekteki onaylı/bekleyen maçlar; sayılar listeyle tutarlı; boşken "Yaklaşan maç yok" / "Geçmiş maç yok" / "Bekleyen istek yok"; her kart detay sheet'i açar.
  Kaynak: bugs.md 2026-10-03 batch; `match_detail_sheet.dart:16-27`
- [ ] **REQ-08** · P0 · "Maç Başlat" yeni düzeni ve kort tipi ⚠️
  Adımlar: 1) Rakip Bul → "Maç Oluştur" → "Maç Başlat"; RAKİP SEÇ alanına dokun, açılan sheet'ten bir oyuncu seç 2) "Değiştir"e dokun (ya da seçili oyuncu kartına), sheet'ten başka oyuncu seç 3) Tarih + saat seç; KORT alanına bir kort adı yaz (ya da öneriden seç) 4) KORT TİPİ: "Kapalı" seç; A → B'ye (kendi test hesabın) gönder 5) B'de bildirimi ve maç detayını aç; A'da Profil → MAÇLARIM → Bekleyen kartına bak.
  Beklenen: 1) Sheet kapanır; alanda yalnız seçilen oyuncu kartı + "Değiştir" görünür; klavye kapanır; tarih/saat/kort alanı hemen görünür. 2) Sheet yeniden açılır, arama kutusu boş ve liste tam gelir; seçilen yeni oyuncu alanı değiştirir. 3) Kort, çip ya da sabit açılır liste değil yazılan alan ("Kortun adını yaz"; yazdıkça öneri listesi açılır); kort adı boşken gönder pasif; "Fark etmez" varsayılan seçili. 4) İstek gider. 5) B'nin bildirimi "… (kapalı kort) için maç yapmak istiyor."; detay ve kartlarda "<kort> · Kapalı kort"; Supabase'de (SELECT) `matches.court_type = 'indoor'`. "Fark etmez" seçilirse ek metin yok, `court_type = 'any'`.
  Kaynak: PR #53; `doubles_organise_screen.dart`, `option_labels.dart` (`matchCourtDisplay`), `data_service.dart` (`courtWithTypeTr`, `kMatchCourtTypeColumn`)

- [ ] **REQ-09** · P1 · "Maç Başlat": oyuncu seçimi sheet'te, form kaydırmadan erişilir
  Adımlar: 1) "Maç Başlat"ı aç (tekler, sonra çiftler); hiçbir oyuncu seçmeden ekrana bak (360dp'lik küçük telefonda) 2) RAKİP SEÇ alanına dokun; arama kutusuna bir isim yaz, bir oyuncu seç 3) Alanı tekrar aç, sheet'i aşağı çekerek (ya da boşluğa dokunarak) kapat 4) Çiftler: TAKIMDAŞIN alanından rakip olarak seçtiğin oyuncuyu ara; takımdaşı seç, "✕" ile temizle 5) Arapça'da aynı akışı dene.
  Beklenen: 1) Oyuncu listesi sayfada yok; tekler'de bir, çiftler'de iki seçim alanı ("İsim veya konum ara…"); TARİH & SAAT, KORT, KORT TİPİ ve gönder düğmesi kaydırmadan ekranda (gönder pasif). 2) Sheet açılır, klavye açılınca liste klavyenin üstünde kalır, taşma yok; seçince sheet kapanır, alanda oyuncu kartı + "Değiştir". 3) Kapatınca mevcut seçim aynen kalır. 4) Rakip olarak seçilen oyuncu takımdaş sheet'inde (ve tersi) listelenmez; "✕" takımdaşı boşaltır. 5) Yerleşim sağdan sola doğru, taşma yok.
  Kaynak: `doubles_organise_screen.dart` (`_PlayerPickerSheet`)

### 3.8 Maç sonucu: kurallar ve kenar durumlar (RES)

- [ ] **RES-01** · P1 · Skor doğrulama ve kazanan seçimi
  Adımlar: 1) Yalnız SET 1'i doldur 2) SET 1: 6–4, SET 2: 4–6 3) "Ben kazandım 🏆" seç, sonra "Değiştir" 4) "3. seti ekle", boş bırak; sonra 7–6 yaz 5) Kutuya harf veya 3 haneli sayı yazmayı dene 6) 9–0 ve 6–6 gibi tenis dışı skor gir.
  Beklenen: 1) "Sonucu Kaydet" pasif. 2) KAZANAN'da "Ben kazandım 🏆 / Rakip kazandı" butonları çıkar (setler eşit). 3) Seçim gösterilir, "Değiştir" sıfırlar. 4) 3. set boşken pasif; 7–6 ile kazanan otomatik belirlenir. 5) Yalnız rakam, en çok 2 hane. 6) Kabul edilir (skor kuralı denetimi yok — bilinen); setler eşitse kazanan elle seçilmeli.
  Kaynak: `log_result_screen.dart:76-118, 371-441, 519`
- [ ] **RES-02** · P0 · Kayıtsız (misafir) rakip
  Adımlar: 1) "Kayıtsız Oyuncu" 2) "Telefon numarası (zorunlu)"a 9 hane 3) 10 hane; "İsim (opsiyonel)" boş 4) Setleri girip kaydet; Sonuçlarım'a bak.
  Beklenen: 2) Kaydet pasif. 3–4) Kayıt olur, "column not found" hatası yok; isim boşsa rakip adı olarak **telefon numarası** görünür (`log_result_screen.dart:193-195`); sonuç doğrudan onaylı (onay bildirimi yok).
  Kaynak: ADR-005/006; bugs.md "Guest Opponent Columns"
- [ ] **RES-03** · P1 · Rakip kazandığında iki bakış
  Adımlar: 1) A, B'ye karşı "Rakip kazandı" sonucu kaydeder (ör. 3–6, 4–6) 2) A ve B Sonuçlarım.
  Beklenen: A: "Kaybetti", 3–6, 4–6, "-8 puan". B: "Kazandı", 6–3, 6–4, "+8 puan".
  Kaynak: ADR-012; `models.dart:157-182`
- [ ] **RES-04** · P1 · Sonuç kartı paylaş
  Adımlar: 1) Kayıt sonrası "Maç Sonucu" ekranında "Sonucu Paylaş 🎾".
  Beklenen: AND'de paylaşım sheet'i, metin "Maç sonucum — Korta gel! 🎾 kortagel.com"; masaüstü web'de panoya kopyalanır; `share` olayı (content_type=result_card).
  Kaynak: PR #8, #12
- [ ] **RES-05** · P1 · "Sonuçlarım" ve "Skor Talepleri"
  Adımlar: 1) Maçı olmayan hesapta Profil → "Sonuçlarım" 2) "Skor Talepleri" butonu 3) Maçı olan hesapta Sonuçlarım.
  Beklenen: 1) "Geçmiş maç yok" + "Tamamlanan maçların burada görünür", çökme yok. 2) Aynı Sonuçlarım ekranı açılır (onay bekleyen sonuç listesi değil — bilinen). 3) Yalnız skorlu tamamlanmış maçlar, en yeni üstte; üstteki özet (galibiyet/mağlubiyet/puan) listeyle tutarlı.
  Kaynak: bugs.md 2026-10-03 batch; `profile_screen.dart:300-320`
- [ ] **RES-06** · P1 · Kaydetme sırasında ağ hatası
  Adımlar: 1) Ağı kes, "Sonucu Kaydet" 2) Ağı aç, tekrar kaydet.
  Beklenen: 1) "Sonuç kaydedilemedi: …", ekran takılmaz. 2) Kayıt olur; Sonuçlarım'da tek kayıt.
  Kaynak: `log_result_screen.dart:163-176`
- [ ] **RES-07** · P0 · Sonuç Kaydet rakip boş başlar ⚠️
  Adımlar: 1) Profil → "Sonuç Kaydet" veya hızlı işlem "Skorunu Yükle" (ikisi de rakip verilmeden açılır) 2) Set skorlarını ve kazananı gir, rakip seçme 3) Bir oyuncu çipine dokun 4) Maç detayından "Sonuç Kaydet" ile aç.
  Beklenen: 1) Hiçbir oyuncu seçili değil, etiket "RAKİP SEÇ". 2) "Sonucu Kaydet" pasif. 3) Etiket "RAKİP" olur, Kaydet aktifleşir. 4) Rakip o maçın rakibiyle dolu gelir.
  Kaynak: PR #50; `log_result_screen.dart:104-111, 226-228`; `profile_screen.dart:300-307, 428-432`

### 3.9 Açık maçlar: oluşturma, katılma, durumlar, organizatör (LOB)

> Uygulamada artık "lobi" sözcüğü yok (kod/analytics adları `lobby_*` olarak kalır); kimlikler (LOB) korundu. Açık maçlar 2. sekme **Açık Maçlar**'da. Kart ve yönetim akışları değişmedi, yalnız metinler.

- [ ] **LOB-01** · P0 · Açık maç oluştur
  Adımlar: 1) A: Açık Maçlar sekmesi → "Maç Oluştur" (FAB; doğrudan "Açık Maç" formu açılır) — ya da Rakip Bul → "Maç Oluştur" → "Açık Maç Yayınla" 2) SPOR, "KAÇ OYUNCU ARIYORSUN? (SEN HARİÇ)" (1 / 2 / 3), DAVET EDİLEN SEVİYE (Her seviye / Başlangıç / Orta Seviye / İleri Seviye), TARİH & SAAT (gelecek), KORT (yazılan alan, "Kortun adını yaz"), NOTLAR (OPSİYONEL), "Herkese açık maç" açık → "Maçı Aç 🎾".
  Beklenen: "Açık maç oluşturuldu! Oyuncular artık katılabilir."; form kapanır ve uygulama **Açık Maçlar sekmesine** döner (hangi yoldan açılırsa açılsın, LOB-19); A'nın "AÇTIĞIM MAÇLAR" bölümünde kart ("Yönet" düğmesiyle, Katıl yok); ≤10 sn içinde B'nin "DİĞER AÇIK MAÇLAR" listesinde de görünür; `lobby_created` olayı; kartta, davet sayfasında ve "Yönet" sheet'inde "{n} oyuncu aranıyor" (1 için "1 oyuncu aranıyor"), Tekler/Çiftler yazısı yok. Hata olursa "Maç oluşturulamadı: …". (`players_needed` migration'ı 2026-12-27'de uygulandı; uygulanmamış bir ortamda oluşturma "Maç oluşturulamadı" verir.)
  Kaynak: PR #9; ADR-013, ADR-021; `open_lobby_screen.dart:100`
- [ ] **LOB-01b** · P1 · Oyuncu sayısı varsayılanı spora göre ve spor değişince sıfırlanır
  Ön koşul: `players_needed` migration'ı (2026-12-27'de uygulandı; oluşturma adımı için).
  Adımlar: 1) Açık Maç formunu aç, SPOR = Padel seç; "KAÇ OYUNCU ARIYORSUN? (SEN HARİÇ)" seçimine bak 2) SPOR = Tenis (sonra Badminton, Squash) seç 3) Sayıyı elle 2 yap, sonra SPOR'u değiştir 4) SPOR = Tenis, sayı = 2 ile maçı oluştur.
  Beklenen: 1) Varsayılan 3. 2) Tenis, Badminton, Squash için 1. 3) Spor değişince varsayılan yeniden uygulanır (elle seçim sıfırlanır). 4) Elle seçim korunur: kartta "2 oyuncu aranıyor"; Tekler/Çiftler sorusu formda yok. (Eski sürüm uygulamada bu maç "Çiftler · x/3" görünür; sunucuda dolu/açık durumu yine doğru — bilinen.)
  Kaynak: ADR-021; `open_lobby_screen.dart`; `app_tr.arb` `openLobbyPlayersNeeded`
- [ ] **LOB-02** · P1 · Oluşturma doğrulaması
  Adımlar: 1) Tarih, saat veya kort adı eksikken (boş ya da yalnız boşluk) butona bak 2) Tarih seçicide bugünden önceye ve 60 günden sonraya gitmeyi dene 3) Bugün + **geçmiş bir saat** ile "Maçı Aç 🎾"a bas.
  Beklenen (koda göre): 1) Buton pasif. 2) Seçilemez. 3) "Geçmiş bir saat seçilemez" uyarısı; açık maç oluşturulmaz.
  Kaynak: `open_lobby_screen.dart`, `lib/utils/past_time.dart`
- [ ] **LOB-03** · P0 · Katıl = organizatöre maç isteği
  Adımlar: 1) B: Açık Maçlar → "DİĞER AÇIK MAÇLAR"da A'nın kartında "Katıl" 2) A Bildirim'e bakar.
  Beklenen: B: "<Spor> maçına katılma isteği gönderildi!", kart "İstek gönderildi". A: push + "Yeni Maç İsteği" ("<B adı>, açtığın <spor> maçına katılmak istiyor (<kort>)."), Kabul Et/Reddet (FLOW-01 ile aynı akış); A'nın kartında bekleyen sayısı artar.
  Kaynak: ADR-012; `data_service.dart:1061-1102`
- [ ] **LOB-04** · P1 · Kendi açık maçına katılamazsın
  Beklenen: A'nın kartında "Katıl" yerine "Yönet" düğmesi; hata yoluna düşerse "Bu senin kendi maçın".
  Kaynak: ADR-012
- [ ] **LOB-05** · P1 · Aynı açık maça ikinci istek
  Adımlar: 1) B, isteği bekleyen maça ikinci cihazdan (ya da W'de yenilemeden önce) tekrar "Katıl".
  Beklenen: "Bu maça zaten katılma isteği gönderdin"; ikinci kayıt yok.
  Kaynak: ADR-012
- [ ] **LOB-06** · P0 · Kabul: sayaç, "Katıldın", kadro dolu
  Ön koşul: 1 oyuncu aranan açık maç ("1 oyuncu aranıyor"; ör. Tenis varsayılanı); B ve C istek göndermiş.
  Adımlar: 1) A: "Yönet" → "Maç yönetimi" → "Bekleyen istekler"de B → "Kabul et" 2) A, B, C kartlarına bak.
  Beklenen: "İstek kabul edildi."; A'nın kartında "1/1 kabul · 1 bekleyen"; B'de "Katıldın"; kadro (1) dolduğu için maç "Kadro dolu", C'nin bekleyen isteği varsa C kendi durumunu ("İstek gönderildi") görür, isteği olmayan biri "Kadro dolu" görür.
  Kaynak: ADR-013; `lobbyCardState`
- [ ] **LOB-07** · P1 · 3 oyuncu aranan maçın kadrosu = 3
  Ön koşul: 4 hesap (A + B, C, D) ve bir ek hesap veya C'nin çıkarılması.
  Adımlar: 1) A, "KAÇ OYUNCU ARIYORSUN? (SEN HARİÇ)" = 3 (Padel varsayılanı) ile açık maç açar 2) B, C, D katılır, A üçünü kabul eder 3) Başka biri katılmayı dener.
  Beklenen: Sayaç "3/3 kabul"; maç dolar; yeni katılım "Bu maçın kadrosu dolu." / "Kadro dolu".
  Kaynak: ADR-013, ADR-021; `models.dart`
- [ ] **LOB-07b** · P1 · 2 oyuncu aranan maç 2'de dolar
  Ön koşul: `players_needed` migration'ı (2026-12-27'de uygulandı; eski kuralla 2 oyunculu maç yok); 3 hesap (A, B, C) + D.
  Adımlar: 1) A, 2 oyuncu aranan açık maç açar (kartta "2 oyuncu aranıyor") 2) B ve C katılır; A B'yi kabul eder, sonra C'yi 3) D katılmayı dener.
  Beklenen: B kabulünden sonra sayaç "1/2 kabul" ve maç hâlâ açık (D katılabilir); C kabulünden sonra "2/2 kabul", maç "Kadro dolu"; D "Kadro dolu" görür / zorlarsa "Bu maçın kadrosu dolu.". Üçüncü kabul sunucuda reddedilir.
  Kaynak: ADR-021; `docs/migrations/2026-12-27_lobby_players_needed_applied.sql`
- [ ] **LOB-08** · P2 · Bekleyen istek sınırı 10
  Ön koşul: 11 hesap gerekir — pratik değilse "denenmedi".
  Beklenen: 11. kişi "Şimdilik dolu / Organizatör yanıtlayınca yer açılır"; denerse "Bu maçta bekleyen istek sınırına ulaşıldı. Organizatör yanıtlayınca tekrar dene."; organizatör birini yanıtlayınca bir yer açılır.
  Kaynak: ADR-013
- [ ] **LOB-09** · P1 · Reddet ve Çıkar
  Adımlar: 1) A, bekleyen bir isteği "Reddet" 2) Kabul edilmiş birini "Çıkar" → "Oyuncuyu çıkar?" penceresini onayla (metin: "<ad> çıkarılacak, isteği iptal edilecek ve bilgilendirilecek.").
  Beklenen: 1) "İstek reddedildi."; istekçiye ret bildirimi. 2) "Oyuncu maçtan çıkarıldı."; çıkarılana "Maçtan Çıkarıldın" bildirimi ("<ad> seni maçtan çıkardı.", +push), maçı iptal; sayaçlar güncellenir; dolu maç tekrar açılır.
  Kaynak: ADR-013; `data_service.dart:1134-1162`
- [ ] **LOB-10** · P0 · Maçı kapat
  Ön koşul: B bekleyen, C kabul edilmiş.
  Adımlar: 1) A: "Yönet" → "Maçı kapat" → "Maç kapatılsın mı?" → onay 2) B ve C'ye bak; B'nin bildirimini oku.
  Beklenen: "Maç kapatıldı."; maç herkesin listesinden kalkar (A'nın "AÇTIĞIM MAÇLAR"ı boşalırsa bölüm kaybolur); B'nin isteği reddedilir ve bildirilir; C'nin maçı **korunur** (Yaklaşan'da kalır). B'ye giden sunucu bildirimi: "Maç Kapandı" / "Organizatör maçı kapattı…".
  Kaynak: ADR-013; `docs/migrations/2026-12-26_no_lobi_wording_applied.sql`
- [ ] **LOB-11** · P2 · Zamanı geçen açık maç
  Adımlar: 1) Yakın saatli test maçı aç, saat geçince listeye ve linkine bak.
  Beklenen: Listeden kalkar (otomatik kapanma yok, liste filtreler); linkle "Bu maç artık açık değil".
  Kaynak: PR #12; `data_service.dart:780-799`
- [ ] **LOB-12** · P1 · Özel (herkese açık olmayan) açık maç
  Adımlar: 1) "Herkese açık maç" kapalı maç oluştur 2) B listeye ve linke bakar.
  Beklenen: A "AÇTIĞIM MAÇLAR"da görür; B listede görmez, linkle "Bu maç artık açık değil".
  Kaynak: PR #12; key_facts → lobbies RLS
- [ ] **LOB-13** · P1 · Her izleyene doğru kart durumu
  Adımlar: 1) Aynı maçı A, B (istekli), C (isteksiz) ile karşılaştır.
  Beklenen: A "Yönet" + "{n} istek"; B "İstek gönderildi" / "Katıldın"; C "Katıl" / "Şimdilik dolu" / "Kadro dolu".
  Kaynak: ADR-013
- [ ] **LOB-14** · P0 · Açık Maçlar sekmesi ve alt menü
  Adımlar: 1) Alt menüyü oku (360px, gerçek font) 2) Açık Maçlar'a geç 3) Listeyi aşağı çekip bırak 4) Rakip Bul'a dön, kaydır.
  Beklenen: 1) Sıra Rakip Bul · Açık Maçlar · Mesajlar · Bildirim · Profil; tüm etiketler tek satır, kesilme/taşma yok (de, ru'da da). 2) Başlık "Açık Maçlar"; "Maç Oluştur" FAB görünür. 3) Liste yenilenir (liste boşken de çekilebilir). 4) Rakip Bul'da açık maç şeridi / "Lobi Oluştur" bağlantısı yok; yaklaşan maçlar ve oyuncu listesi eskisi gibi. Mesajlar'da FAB yok.
  Kaynak: `main_shell.dart:176-250`; `open_matches_screen.dart`
- [ ] **LOB-15** · P0 · "Açtığım maçlar" / "diğer açık maçlar" ayrımı
  Ön koşul: A en az 1 açık maç açmış, B de en az 1 açık maç açmış.
  Adımlar: 1) A: Açık Maçlar'a bak 2) A'nın tüm açık maçlarını kapat (LOB-10), tekrar bak 3) A'nın hiç açık maçı yokken B'nin maçı olduğunu doğrula 4) B'nin maçlarını kapat, A yeniden bir maç açsın; A'nın sekmesine bak (başka kimsenin açık maçı yok).
  Beklenen: 1) Önce "AÇTIĞIM MAÇLAR" (A'nın kartları, "Yönet" düğmesiyle), altında "DİĞER AÇIK MAÇLAR" (yalnız B ve diğerleri; A'nınkiler burada yok; Filtrele + Sıralama düğmeleri). 2) "AÇTIĞIM MAÇLAR" bölümü tamamen kaybolur; "DİĞER AÇIK MAÇLAR" kalır. 3) Aynı. 4) "AÇTIĞIM MAÇLAR" altında A'nın kartı, ardından **yine** "DİĞER AÇIK MAÇLAR" başlığı ve altında "Şu an başka oyuncuların açık maçı yok."; Filtrele/Sıralama düğmeleri yok. Kendi maçların filtre/sıralamadan etkilenmez.
  Kaynak: `open_matches_screen.dart:136-209`
- [ ] **LOB-16** · P1 · Filtrele
  Ön koşul: "diğer" açık maçlar arasında farklı spor, tarih (bugün / 7+ gün sonra), seviye (Her seviye dahil) ve farklı aranan oyuncu sayısı (1 / 2 / 3) olsun (gerekirse ek hesapla açtır).
  Adımlar: 1) "Filtrele" → sheet'te Spor, Tarih (Tümü / Bugün / 7 gün içinde), Seviye, "Aranan oyuncu" (Tümü / 1 / 2 / 3) seçeneklerini sırayla dene → "Uygula" 2) Seviye = Orta Seviye uygula; "Her seviye" maçlara bak 3) Sheet'te "Temizle" → "Uygula".
  Beklenen: 1) Liste seçilen koşula uyar ("Aranan oyuncu" = 2 yalnız "2 oyuncu aranıyor" kartlarını gösterir; eski sürümden gelen `players_needed`'sız maçlar format kuralıyla 1 veya 3 sayılır); filtre varsayılan dışındayken "Filtrele" düğmesi aktif görünür. 2) Orta Seviye'ye davetli maçlar + "Her seviye" maçlar görünür (Her seviye maçlar her seviyede çıkar); diğer seviyeye özel maçlar gizli. 3) Tüm filtreler "Tümü"ne döner, tam liste gelir. Filtreler yalnız "DİĞER AÇIK MAÇLAR"ı etkiler, kendi maçlarını değil.
  Kaynak: `open_matches_screen.dart:30-70, 402-500`
- [ ] **LOB-17** · P1 · Sıralama
  Adımlar: 1) "Sıralama" sheet'ini aç 2) Varsayılana bak 3) "En çok boş yer" seç 4) "En yakın tarih"e dön.
  Beklenen: 2) Varsayılan "En yakın tarih": tarihi en yakın üstte. 3) Boş yeri en çok olan üstte (3 oyuncu aranan maç 1 aranandan fazla boş yer taşır), sıralama seçilince sheet kapanır ve "Sıralama" düğmesi aktif görünür. 4) Düğme normale döner.
  Kaynak: `open_matches_screen.dart:505-560`
- [ ] **LOB-18** · P1 · Boş durumlar ve "Temizle"
  Adımlar: 1) Hiçbir maça uymayan bir filtre birleşimi seç (ör. Bugün + Aranan oyuncu 3 + İleri Seviye) 2) "Bu filtrelere uyan açık maç yok." altındaki "Temizle"ye dokun 3) (Hiç açık maç olmayan bir ortamda ya da tüm maçlar kapalıyken) sekmeye bak.
  Beklenen: 1) "DİĞER AÇIK MAÇLAR" başlığı ve Filtrele/Sıralama düğmeleri yerinde; kart yerine "Bu filtrelere uyan açık maç yok." + "Temizle". 2) Filtreler sıfırlanır, liste geri gelir. 3) Hiç açık maç yoksa (kendininki de) yalnız "Şu an açık maç yok. İlkini sen aç, oyuncular katılsın." kutusu; bölüm başlıkları, "Şu an başka oyuncuların açık maçı yok." satırı ve filtre düğmeleri yok (iki boş durum üst üste gelmez); aşağı çekme yine çalışır.
  Kaynak: `open_matches_screen.dart:159, 175-209, 282-304`
- [ ] **LOB-19** · P0 · Oluşturduktan sonra Açık Maçlar sekmesine inme
  Adımlar: 1) A: Rakip Bul → "Maç Oluştur" → "Açık Maç Yayınla" → formu doldur → "Maçı Aç 🎾" 2) Aynısını Açık Maçlar sekmesindeki FAB'dan tekrarla 3) Mesajlar sekmesindeyken bir davet linki açıp (girişli) "Açık maçlara göz at" ile git (LINK-05).
  Beklenen: 1–2) Başarı mesajından sonra, başlangıç sekmesi ne olursa olsun, Açık Maçlar sekmesi açılır; yeni maç "AÇTIĞIM MAÇLAR"ın içinde görünür (elle yenilemek gerekmez). 3) Aynı sekmeye iner.
  Kaynak: `open_lobby_screen.dart:100`; `lobby_link_screen.dart:85`; `push_service.dart:11`

- [ ] **LOB-20** · P1 · Kort alanı: yazma, öneri ve ilk 60 karakter
  Ön koşul: `docs/migrations/2026-12-27_court_city_applied.sql` (2026-12-27'de uygulandı). A'nın profil konumu Çanakkale gibi İstanbul dışı bir il; aynı ilde B bir açık maç açmış, kortu "Kordon Tenis Kulübü".
  Adımlar: 1) A: açık maç formunda (sonra "Maç Başlat"ta ve istek sheet'inde) KORT alanına dokun, boşken ve "kor" yazarken listeye bak 2) Önerilen "Kordon Tenis Kulübü"nü seç 3) Alanı temizle, ' kordon  tenis kulubu ' (farklı harf/boşluk) yaz, maçı aç 4) 60 karakterden uzun bir ad yapıştır.
  Beklenen: 1) Öneriler A'nın şehrindeki kortlardan gelir; İstanbul'un 6 sabit kortu **çıkmaz**. 2) Alan "Kordon Tenis Kulübü" olur. 3) Kayıtlı ad mevcut yazımla ("Kordon Tenis Kulübü") aynıdır (büyük/küçük harf, boşluk, Türkçe harf farkı yok sayılır, yeni yazım açılmaz). 4) Alan 60'ta keser. Enter yalnız klavyeyi kapatır, yazılan adı ilk öneriyle değiştirmez.
  Kaynak: ADR-022; `widgets/court_field.dart`; `court_suggestions()`
- [ ] **LOB-21** · P1 · İstanbul tohum kortları ve kort zorunluluğu
  Ön koşul: profil konumu İstanbul'da bir ilçe (A). Tohum listesi migration'sız da gelir.
  Adımlar: 1) A: üç yerde (açık maç formu, "Maç Başlat", istek sheet'i) KORT alanını aç, boşken listeye bak 2) Alanı boş / yalnız boşluk bırak, gönder/aç düğmesine bak 3) Konumu İstanbul dışı bir ile (ör. Çanakkale) çevir, uygulamayı yeniden aç, aynı alana bak.
  Beklenen: 1) Eski 6 kort (ör. "Beşiktaş JK Tenis Kortları", "Caddebostan Tenis Kortları") önerilir ve seçilebilir; başka bir ad da serbestçe yazılabilir (liste kısıtlama değil). 2) Düğme pasif ("Maçı Aç 🎾", "Maç Başlat" gönderimi, "İstek Gönder 🎾"); istek sheet'inde rakibin tercih ettiği kort varsa alan onunla dolu gelir. 3) 6 sabit kort artık önerilmez.
  Kaynak: ADR-022; `config/court_options.dart`
- [ ] **LOB-22** · P0 · Açık Maçlar şehir filtresi
  Ön koşul: migration uygulanmış; A (Çanakkale) ve B (İstanbul) birer açık maç açmış; ayrıca migration öncesinden şehri boş kalmış bir açık maç varsa (ya da yok, 3. adım atlanır).
  Adımlar: 1) A: Açık Maçlar → "Filtrele" → "Şehir" satırına bak; varsayılanı oku, listeye bak 2) "Tümü" seç → "Uygula"; kartlardaki kort satırına bak 3) Şehri boş maç var mı bak 4) Varsayılana dön ("Temizle"), yalnız A'nın şehrinde başka kimsenin açık maçı olmayacak şekilde (B'nin maçını kapat) "DİĞER AÇIK MAÇLAR"a bak, "Tüm şehirleri göster"e dokun.
  Beklenen: 1) "Şehir": "Şehrim (Çanakkale)" (seçili) / "Tümü"; listede yalnız Çanakkale maçları, İstanbul olanı yok. 2) Her iki şehrin maçları görünür, diğer oyuncuların kartlarında kort satırı "<kort> · <şehir>". 3) Şehri boş (eski) maçlar yalnız "Tümü"de görünür. 4) "Çanakkale için açık maç yok." + "Tüm şehirleri göster"; dokununca "Tümü" olur, liste gelir. Yalnız şehir filtresi varken "Temizle" düğmesi çıkmaz; başka filtre de varsa çıkar ve şehir varsayılanına döner.
  Migration uygulanmadan: "Şehir" satırı yok, tüm açık maçlar her zaman görünür (konum çözülemeyen kullanıcıda da satır yok).
  Kaynak: ADR-022; `open_matches_screen.dart` (`_Filters`, `_NoFilterMatch`)
- [ ] **LOB-23** · P1 · Eski sürümden açılan maça şehir yazılır
  Ön koşul: migration uygulanmış; Play'deki eski bir build'in yüklü olduğu bir telefon (kort listesi 6 sabit kort). Not: migration'ın 6. bölümü 2026-12-27'de çalıştırıldı; o an açık/dolu olan 7 maç "İstanbul, TR" aldı. Daha eski kapanmış maçların şehri boştur ve yalnız "Tümü"de görünür (LOB-22).
  Adımlar: 1) Eski build'de A (İstanbul dışı bir ilde) açık maç aç; kortu listedeki 6'dan biri olsun 2) Supabase'de (SELECT) `select court, city from lobbies order by created_at desc limit 1` 3) Yeni build'de B (A'nın şehri) Açık Maçlar → varsayılan filtre.
  Beklenen: 1) Oluşur (hata yok). 2) `city` = A'nın şehir anahtarı (ör. "Çanakkale, TR"); uygulama `city` göndermemiştir, tetikleyici doldurmuştur. 3) Maç B'nin "Şehrim" listesinde görünür. (Migration öncesi açılmış maçlar için doldurma çalıştırılmadıysa onlar NULL kalır. Konumu çözülemeyen kullanıcının maçında `city` NULL kalır; yalnız "Tümü"de görünür.)
  Kaynak: ADR-022; `lobby_set_city_trg`

- [ ] **LOB-24** · P0 · Özel açık maçın kortu katılma istekleriyle sızmaz
  Ön koşul: migration uygulanmış; A, B, C aynı ilde (ör. Çanakkale); aynı ilde kimsenin kullanmadığı bir ad (ör. "Gizli Bahçe Kortu").
  Adımlar: 1) A: "Herkese açık maç" **kapalı** ile bu kortta açık maç aç 2) B ve D (iki farklı hesap; D yoksa B ve ikinci bir hesap) A'nın maçına doğrudan katılma isteği gönder (davet linki ile; liste dışı) 3) C: açık maç formunda, "Maç Başlat"ta ve istek sheet'inde KORT alanını aç, "gizli" yaz 4) A: aynı alana bak.
  Beklenen: 3) C'ye "Gizli Bahçe Kortu" önerilmez (iki ayrı oyuncunun katılma isteği olsa bile; lobiye bağlı maçlar öneriye girmez). 4) A kendi özel maçının kortunu önerilerde görür.
  Kaynak: ADR-022; `court_suggestions()` (`lobby_id IS NULL` kuralı)
- [ ] **LOB-25** · P1 · İstek sheet'i, klavye açık, küçük ekran
  Adımlar: 1) ~640dp yüksekliğinde ekranda (telefon ya da W'de 360×640 görünüm) Rakip Bul → bir kartta "İste" 2) KORT ("Kort adı") alanına dokun, klavye açıkken yaz 3) Sheet'i kaydır, "İstek Gönder 🎾"e ulaş 4) Aynısını Almanca ve Arapça'da tekrarla.
  Beklenen: Sheet kaydırılır, "Overflowed" şeridi yok; öneri listesi alanın üstünde/altında en çok yer olan yöne açılır ve taşmaz; klavye açıkken de "İstek Gönder 🎾"e kaydırarak ulaşılır; kort adı boşken düğme pasif.
  Kaynak: ADR-022; `match_request_sheet.dart`, `court_field.dart`

- [ ] **LOB-26** · P1 · "Şunu mu demek istedin" önerisi (yalnız istemci)
  Ön koşul: öneri listesinde "Club Sporium" ve "Kort 1" var. İkisi de İstanbul seed listesinde yok: test eden önce bu kort adlarıyla kendi açık maçlarını açsın (kendi maçlarının kortları her zaman öneriye girer).
  Adımlar: 1) KORT alanına "club sporyum" yaz 2) Alttaki öneriye dokun 3) Alanı temizle, tekrar "club sporyum" yaz, öneriyi yok say, maçı aç / gönder 4) "Kort 2" yaz (listede "Kort 1" var) 5) "Clb" (3 karakter) yaz 6) Üç yerde de dene (açık maç formu, "Maç Başlat", istek sheet'i).
  Beklenen: 1) Alanın altında "Şunu mu demek istedin: Club Sporium?" çıkar. 2) Alan "Club Sporium" olur, öneri kaybolur. 3) Yok sayınca yazılan "club sporyum" (boşluklar toparlanmış) olduğu gibi kaydedilir. 4) "Kort 1" ile rakamlar farklı olduğu için öneri çıkmaz. 5) 4 karakterden kısa yazıda öneri çıkmaz. 6) Üçünde aynı; taşma yok (de/ar dahil).
  Kaynak: ADR-022; `court_field.dart`, `app_tr.arb` `courtDidYouMean`
- [ ] **LOB-27** · P1 · Yeni kullanılan kort uygulamayı yeniden başlatmadan önerilir
  Ön koşul: migration uygulandı; A'nın şehrinde kullanılmamış bir ad (ör. "Deneme Kortu 7").
  Adımlar: 1) A: açık maç formuna "Deneme Kortu 7" yazıp maçı aç 2) Uygulamayı kapatmadan yeni bir form aç, KORT alanına "deneme" yaz 3) Aynısını "Maç Başlat" ve istek sheet'i (istek gönder) sonrası tekrarla, her seferinde yeni bir ad kullan.
  Beklenen: 2) "Deneme Kortu 7" önerilir. 3) Başarılı gönderimden sonra o ad bir sonraki formda önerilir (yenileme arka planda, gönderimi bekletmez). Gönderim başarısızsa öneri listesi değişmez; öneri yenilemesi hata verirse son liste kalır.
  Kaynak: ADR-022; `data_service.dart` `refreshCourtSuggestions()`

### 3.10 Açık maç davet linki (LINK)

- [ ] **LINK-01** · P1 · Linki paylaş
  Adımlar: 1) Açık maç kartında "Davet et" 2) "Maç yönetimi"nde "Davet linkini paylaş".
  Beklenen: AND'de paylaşım sheet'i; metin "… / Korta gel! maçına katıl: https://kortagel.com/l/<id>"; D'de panoya kopyalanır, "Davet linki kopyalandı — WhatsApp'a yapıştır."; `share` olayı (content_type=lobby).
  Kaynak: PR #12
- [ ] **LINK-02** · P0 · Girişsiz kullanıcı: önizleme
  Adımlar: 1) Gizli pencerede linki aç.
  Beklenen: Açılışa atılmaz; "Maç daveti", "Organizatör: <ad>", "Kaydol ve katıl" + "Katılmak için ücretsiz hesap aç — 1 dakika sürer."; `lobby_link_opened` signed_in=no.
  Kaynak: PR #12
- [ ] **LINK-03** · P1 · Girişli kullanıcı
  Adımlar: 1) B girişliyken linki aç → "Katıl".
  Beklenen: Durum butonu Açık Maçlar kartıyla aynı; katılım LOB-03 gibi; `lobby_joined` source=link.
  Kaynak: PR #12
- [ ] **LINK-04** · P0 · Girişsiz → kaydol → açık maça dönüş
  Adımlar: 1) Girişsiz linki aç → "Kaydol ve katıl" 2) OTP + sihirbazı tamamla.
  Beklenen: Sihirbaz sonunda ana ekran yerine **o maçın** davet sayfası açılır. Analytics: `lobby_link_opened` → `sign_up` → `lobby_joined`(link).
  Kaynak: PR #12; key_facts → Lobby links
- [ ] **LINK-05** · P1 · Kapalı / özel / bilinmeyen / geçmiş açık maç; "göz at"
  Adımlar: 1) Kapatılmış maçın linki 2) `/l/abc` 3) Geçmiş maçın linki 4) Uçak modunda bir link 5) (Girişliyken) 1'de "Açık maçlara göz at"a dokun 6) (Girişsizken) aynı ekranda düğmeye bak.
  Beklenen: 1–3) "Bu maç artık açık değil" + "Kapanmış, dolmuş ya da silinmiş olabilir. Diğer açık maçlara göz at." + "Açık maçlara göz at". 4) "Maç yüklenemedi. Bağlantını kontrol edip tekrar dene." + "Tekrar dene". Dolu (full) herkese açık maç önizlenebilir. 5) Ana ekran **Açık Maçlar sekmesinde** açılır (Rakip Bul'da değil). 6) Girişsizken bu ekrandaki düğme "Başla" olur ve kayda yönlendirir ("Kaydol ve katıl" yalnız açık bir maçın önizlemesinde görünür).
  Kaynak: PR #12; `data_service.dart:768-783`; `lobby_link_screen.dart:82-87`
- [ ] **LINK-06** · P1 · Web: doğrudan URL ve yenileme
  Adımlar: 1) kortagel.com/l/<id>'yi adres çubuğuna yapıştır 2) F5 3) Geri tuşu.
  Beklenen: Her seferinde açık maç (davet) sayfası; 404 yok; geri mantıklı.
  Kaynak: PR #12
- [ ] **LINK-07** · P0 · Android: link uygulamada açılır (App Links)
  Adımlar: 1) Play'den kurulu telefonda linki WhatsApp/Notlar'dan aç.
  Beklenen: Tarayıcı yerine Korta gel! açılır. Açılmıyorsa `adb shell pm get-app-links com.kortagel.app` → `kortagel.com: verified` olmalı; değilse assetlinks'te Play SHA-256 eksik (REL-08).
  Kaynak: PR #12, #16, #17; key_facts → Lobby links
- [ ] **LINK-08** · P2 · WhatsApp önizlemesi
  Beklenen: Genel "Korta gel!" kartı (maça özel önizleme yok — bilinen).
  Kaynak: key_facts → Lobby links

### 3.11 Mesajlaşma (MSG)

- [ ] **MSG-01** · P0 · Mesaj iki yönde ve kalıcı
  Adımlar: 1) A, B'ye ilk mesajı yazar (profil → mesaj butonu) 2) B: Mesajlar sekmesi (≤10 sn) 3) B sohbeti açık tutarken A yeni mesaj yazar 4) A sohbetten çıkıp yeniden açar; A'nın Mesajlar listesine bakar.
  Beklenen: 2) B'de konuşma + rozet. 3) Açık sohbette ≤4 sn'de gelir. 4) Mesaj kaybolmaz; konuşma A'nın listesinde de var.
  Kaynak: bugs.md "Chat Messages 'Disappear'…"
- [ ] **MSG-02** · P0 · Gönderilemeyen mesaj
  Adımlar: 1) Ağı kes, mesaj gönder 2) Ağı aç, hatalı baloncuğa dokun.
  Beklenen: 1) Baloncukta hata ikonu + "Mesaj gönderilemedi. Tekrar denemek için mesaja dokun."; mesaj kaybolmaz. 2) Gönderilir, karşı tarafa tek kez ulaşır.
  Kaynak: bugs.md; `messages_screen.dart:510-530`
- [ ] **MSG-03** · P2 · Baloncuk çift görünmez
  Beklenen: Gönderilen mesaj bir an bile çift görünmez; sıra zamana göre. (Cihazda hiç yeniden üretilmedi — görürsen bildir.)
  Kaynak: bugs.md 2026-10-03 batch
- [ ] **MSG-04** · P0 · Okunmamış rozetleri (gelen kutusu RPC'si)
  Adımlar: 1) A, B'ye 3 mesaj gönderir; B Mesajlar sekmesini açmadan alt menü rozetine bakar 2) Mesajlar'da satırdaki sayı ve "Okunmamış" çipindeki sayı 3) B sohbeti açar 4) Sohbet açıkken A 1 mesaj daha gönderir 5) B çıkar.
  Beklenen: 1–2) Alt menü rozeti 3, satırda 3, çipte 1 (konuşma sayısı). 3) Hepsi 0'a düşer, ≤10 sn içinde B'nin diğer cihazında da. 4–5) Yeni mesaj okunmuş sayılır, rozet 0 kalır. Gönderen tarafta ✓ = gönderiliyor, ✓✓ = gönderildi (okundu bilgisi **yok**). PR #44 sonrası bu akış canlı denenmedi — dikkatle bak.
  Kaynak: PR #13, #44 ("Not covered"); `messages_screen.dart:682-689`
- [ ] **MSG-05** · P1 · Gelen kutusu sırası ve içerik
  Adımlar: 1) Üç test hesabıyla yazış 2) Sırayla yeni mesaj gönder.
  Beklenen: Kişi başına tek satır; en yeni mesajlı üstte; son mesaj, karşı tarafın adı/avatarı; avatar/ad profile, satır sohbete gider. (Liste en çok 200 konuşma.)
  Kaynak: PR #44
- [ ] **MSG-06** · P1 · Gelen kutusu araması ve çipler
  Adımlar: 1) "İsim veya mesaj ara…"ya kişi adının ve son mesajın bir parçasını yaz 2) Adı "İ" ile başlayan kişiyi küçük "i" ile ara (ör. "ipek") 3) Çipler: Tümü / Okunmamış / Maç Eşleri.
  Beklenen: 1) Ad veya son mesajda eşleşenler. 2) "ipek" → "İpek", "cagla" → "Çağla" bulunur (Türkçe katlama, `searchConversations`). 3) Okunmamış = okunmamış mesajı olanlar; Maç Eşleri = seninle herhangi bir maçı olanlar.
  Kaynak: PR #1, #2; `messages_screen.dart:48-66`
- [ ] **MSG-07** · P1 · Sohbet sayfalaması (son 50 + eski sayfalar)
  Ön koşul: A–B arasında 55+ mesaj (kısa mesajlarla "1"…"55" yaz).
  Adımlar: 1) Sohbeti aç 2) Yukarı kaydır 3) En üstte 10 sn bekle 4) Sohbeti kapat; B 3 yeni mesaj gönderir; A yeniden açar.
  Beklenen: 1) Son 50 mesaj. 2) Eskiler yüklenir; sıra doğru, tekrar yok. 3) 4 sn'lik yenileme eski sayfaları silmez. 4) Yeni mesajlar ile öncekiler arasında boşluk yok. (İlk sayfa ekranı doldurmuyorsa eski sayfa yüklenmez — bilinen; 50 balonla normal ekranda olmaz.)
  Kaynak: PR #44; todo.md
- [ ] **MSG-08** · P2 · Mesaj yönü (Arapça)
  Adımlar: 1) Arapça arayüzde Latin ve Arapça karışık mesaj yaz.
  Beklenen: Metin kendi yönünü korur; baloncuk düzeni arayüz yönünde; zaman damgaları seçili dilde.
  Kaynak: PR #37
- [ ] **MSG-09** · P1 · Mesaj push'u
  Adımlar: 1) B uygulamayı arka plana alır 2) A art arda 3 mesaj gönderir 3) B push'a dokunur.
  Beklenen: Gönderen başına tek (gruplanmış) bildirim; dokununca Mesajlar sekmesi.
  Kaynak: PR #13; key_facts → Push
- [ ] **MSG-10** · P2 · Aynı hesap iki cihazda
  Adımlar: 1) B aynı hesapla W ve AND'de 2) Birinde sohbeti oku.
  Beklenen: Diğerinde ≤10 sn'de rozet düşer (yoklama, gerçek zamanlı değil).
  Kaynak: PR #13, #44

### 3.12 Bildirimler (NOT)

- [ ] **NOT-01** · P1 · Liste, çipler, gruplar
  Adımlar: 1) Bildirim sekmesi 2) Çipler: Tümü / Maçlar / Diğer.
  Beklenen: En yeni üstte; gruplar "Bugün / Dün / Bu Hafta" (48 saatten eski her şey "Bu Hafta" altında); Maçlar = istek, kabul, ret, sonuç, iptal; Diğer = değerlendirme, hatırlatma, yakındaki oyuncu; Tümü ve Diğer'de üstte yakındaki oyuncu sayısı kutusu (dokununca Harita); boşken "Bildirim yok".
  Kaynak: PR #2, #44; `notifications_screen.dart:94-116, 306-314`
- [ ] **NOT-02** · P0 · Rozet = gerçek okunmamış sayısı; "Tümünü oku"
  Adımlar: 1) Birkaç bildirim oluştur (FLOW/REQ) 2) Alt menü rozeti, Rakip Bul'daki çan rozeti ve başlıktaki sayı 3) "Tümünü oku".
  Beklenen: Üç sayı aynı; liste en çok 50 kayıt gösterse de rozet tüm okunmamışları sayar (50+ olabilir); "Tümünü oku" sonrası hepsi 0, link kaybolur.
  Kaynak: bugs.md '"Mark All Read" Badge…'; PR #44; `data_service.dart:669-683`
- [ ] **NOT-03** · P0 · Push izni (Android 13+)
  Adımlar: 1) Temiz kurulum → giriş → ana ekran 2) "İzin ver" 3) Ayrı bir temiz kurulumda "İzin verme".
  Beklenen: İzin açılışta değil, ana ekran yüklenince sorulur; `push_permission` authorized/denied; reddedilince push gelmez ama uygulama çalışır, bildirimler sekmede görünür.
  Kaynak: PR #13
- [ ] **NOT-04** · P1 · Push'a dokununca doğru sekme
  Beklenen: Maç isteği/yanıt push'u → Bildirim sekmesi (4. sıra); mesaj push'u → Mesajlar (3. sıra; yeni Açık Maçlar sekmesi araya girdiği için indeksler kaydı, davranış aynı); uygulama kapalıyken de; `push_opened` (tab=alerts/messages).
  Kaynak: PR #13
- [ ] **NOT-05** · P2 · Uygulama öndeyken banner yok
  Beklenen: Android bildirimi gösterilmez; veri ≤10 sn'de sessizce yenilenir (bilinen).
  Kaynak: key_facts → Push
- [ ] **NOT-06** · P1 · Hesap değişince push kime gider
  Adımlar: 1) Telefonda A çıkış yapar, B girer 2) Başka cihazdan A'ya, sonra B'ye istek gönder.
  Beklenen: Telefona yalnız B'ninki gelir (çıkışta token silinir).
  Kaynak: PR #13; `profile_screen.dart:508-513`
- [ ] **NOT-07** · P2 · Bildirim metinleri Türkçe (bilinen)
  Adımlar: 1) Dili İngilizce yap, istek/kabul/ret bildirimi al.
  Beklenen: Başlık/gövde Türkçe ("Yeni Maç İsteği", "Maç İsteğin Kabul Edildi"); çipler, butonlar, gruplar çevrili. Hata değil (ADR-011).
  Kaynak: ADR-011
- [ ] **NOT-08** · P1 · Aksiyon butonları yalnız ilgili türlerde
  Beklenen: "Reddet / Kabul Et" yalnız maç isteğinde (yanıtlanınca kalıcı olarak kalkar); "İtiraz Et / Onayla" yalnız onay bekleyen sonuç (n8n) bildiriminde; diğerlerinde buton yok.
  Kaynak: `models.dart:284-285`; `notifications_screen.dart:566-612`
- [ ] **NOT-09** · P2 · Sekme geçişinde durum korunur
  Adımlar: 1) Rakip Bul'da kaydır/ara/filtrele 2) Başka sekmeye geç, dön.
  Beklenen: Kaydırma, arama ve filtre korunur.
  Kaynak: CLAUDE.md (IndexedStack)
- [ ] **NOT-10** · P2 · Bildirimler sayfasının geri butonu
  Beklenen: Çan ikonuyla açılınca geri butonu var ve çalışır; alt menüden açılınca yok.
  Kaynak: bugs.md 2026-10-03 batch; `notifications_screen.dart:217-222`

### 3.13 Dil: 12 dil, Arapça RTL, tarih formatları (LANG)

- [ ] **LANG-01** · P1 · İlk açılışta cihaz dili
  Adımlar: 1) Kayıtlı dil tercihi olmayan temiz kurulumda telefon dilini sırayla Türkçe, Almanca, Japonca, desteklenmeyen bir dil (ör. Lehçe) yap, uygulamayı aç.
  Beklenen: Desteklenen dilde o dil; desteklenmeyende **İngilizce**; telefon listesindeki ilk desteklenen dil kazanır.
  Kaynak: PR #37
- [ ] **LANG-02** · P0 · Dil seçimi kalıcı, iki yerden
  Adımlar: 1) Açılışta globe butonundan dil seç 2) Girişten sonra Profil → "Dil"den başka dil seç 3) Uygulamayı tamamen kapat-aç (force-stop).
  Beklenen: 12 dil (tr, en, de, fr, es, pt, it, ru, ar, hi, zh, ja), "Sistem dili" seçeneği yok; seçim korunur. (Emülatör anlık görüntüsünde geri dönebilir — gerçek cihazda dene.)
  Kaynak: PR #37; bugs.md emülatör notu
- [ ] **LANG-03** · P1 · Her dilde ana ekranlar çevrili
  Adımlar: 1) 12 dilin her birinde: açılış, e-posta, OTP, Rakip Bul, Açık Maçlar, Mesajlar, Bildirim, Profil, Düzenle, Açık Maç formu, Sonuç Kaydet, silme penceresi.
  Beklenen: Ham anahtar, karışık dil yok; bariz makine çevirisi hatalarını listele (Bölüm 4).
  Kaynak: PR #37
- [ ] **LANG-04** · P0 · Arapça RTL yerleşimi
  Adımlar: 1) Dil = العربية 2) Ana ekranlar, sheet'ler, açık maç kartları, Filtrele/Sıralama sheet'leri, geri okları.
  Beklenen: Düzen sağdan sola; e-posta, OTP, telefon ve skor alanları soldan sağa; wordmark LTR; kullanıcı adları/mesajlar kendi yönünde; taşma yok.
  Kaynak: PR #37; CLAUDE.md
- [ ] **LANG-05** · P2 · Gün kısaltmaları (ar/zh/hi)
  Beklenen: Düzenle'de MÜSAİT GÜNLER ve Profil'deki Müsaitlik özeti kesik/bozuk değil.
  Kaynak: PR #37
- [ ] **LANG-06** · P1 · Tarih/saat biçimi seçili dilde
  Adımlar: 1) tr, en, de, ja'da maç detayı, açık maç kartı (tarih), mesaj zamanı, bildirim zamanı, açık maç tarih seçici.
  Beklenen: Ay/gün adları ve sıra seçili dile uygun.
  Kaynak: ADR-011; CLAUDE.md (`context.localeName`)
- [ ] **LANG-07** · P0 · Kayıtlı değerler Türkçe kalır, etiketler çevrilir
  Adımlar: 1) İngilizce arayüzde seviye "Intermediate", gün ve saat seç, kaydet 2) Türkçe arayüzde başka hesapla bu oyuncuyu ara/filtrele.
  Beklenen: Her dilde etiketler doğru; Orta Seviye filtresinde görünür; eşleşme % dilden etkilenmez.
  Kaynak: ADR-011
- [ ] **LANG-08** · P2 · Hata mesajları seçili dilde
  Adımlar: 1) Almanca'da yanlış kod, hız sınırı, geçersiz e-posta.
  Beklenen: Hepsi Almanca; ham sunucu metni yok.
  Kaynak: PR #31
- [ ] **LANG-09** · P2 · Misafir rakip adı
  Adımlar: 1) İngilizce arayüzde, adı boş misafir sonucu kaydet (RES-02) 2) Sonuçlarım.
  Beklenen (koda göre): Rakip adı olarak telefon numarası görünür. "Misafir Oyuncu" (Türkçe) yalnız adı hiç kaydedilmemiş eski kayıtlarda çıkar — bilinen (ADR-011).
  Kaynak: `log_result_screen.dart:193-195`; `data_service.dart:278-287`
- [ ] **LANG-10** · P2 · Android 13+ uygulama başına dil
  Adımlar: 1) Android Ayarlar → Uygulamalar → Korta gel! → Dil.
  Beklenen: 12 dil listelenir; uygulama içi seçimle çakışırsa not et.
  Kaynak: PR #37
- [ ] **LANG-11** · P1 · Yeni arama alanları RTL'de
  Adımlar: 1) Arapça'da Rakip Bul arama kutusu, Sonuç Kaydet rakip araması, konum seçici araması 2) Latin harfle "istanbul" ve bir test adı yaz, X ile temizle.
  Beklenen: İkon/X/ipucu doğru tarafta, yazı alanı taşmaz; sonuçlar Türkçe arayüzdekiyle aynı; başlık "لاعبون قريبون (n)" doğru sayıyı gösterir.
  Kaynak: PR #44; CLAUDE.md (RTL kuralları)

### 3.14 Tema: açık/koyu, kort temaları (THEME)

- [ ] **THEME-01** · P0 · Koyu modda yazılan metin görünür
  Adımlar: 1) Telefonu koyu moda al 2) E-posta, OTP, ad-soyad, biyografi, Rakip Bul araması, mesaj kutusu, sonuç set kutularına yaz.
  Beklenen: Yazı ve ipucu okunur (koyu üstüne koyu değil).
  Kaynak: PR #22, #32; bugs.md "Typed text invisible…"
- [ ] **THEME-02** · P2 · Kort teması
  Adımlar: 1) Profil → "Kort Teması": Kulüp, Toprak, Sert Kort, Çim.
  Beklenen: Renkler anında değişir; varsayılan Kulüp (lacivert & altın); kapat-aç sonrası korunur.
  Kaynak: PR #1, #7
- [ ] **THEME-03** · P1 · Koyu modda tüm ekranlar
  Beklenen: Okunmaz metin, beyaz kalan kart, kayıp ikon yok; giriş, harita, açık maç, onay pencerelerine özel bak.
  Kaynak: PR #7, #22
- [ ] **THEME-04** · P2 · Anlık tema geçişi
  Beklenen: Uygulama açıkken sistem teması değişince çökmeden geçer.
  Kaynak: PR #22
- [ ] **THEME-05** · P1 · Koyu modda PR #44 parçaları
  Adımlar: 1) Koyu mod + Kulüp ve Toprak temaları 2) Rakip Bul arama kutusu (odaklı/odaksız), liste sonundaki yükleme göstergesi, uçak modunda sayfa sonu hata metni + "Tekrar dene", Sonuç Kaydet ve Maç Başlat rakip arama listesi.
  Beklenen: Hepsi okunur; hata metni ve "Tekrar dene" arka planla karışmaz.
  Kaynak: PR #44

### 3.15 Uzun çeviri ve 360dp taşma (UI)

- [ ] **UI-01** · P0 · Açılış ekranı 360dp, gerçek font
  Adımlar: 1) W 360×740'ta de, es, en, ar, ru, fr açılış ekranı 2) Android'de yazı boyutu %130.
  Beklenen: "Overflowed" şeridi yok; ana buton gerekirse 2 satır; üstte yalnız dil butonu (ayrı giriş linki yok, 1.0.0-8); alttaki onay satırındaki "Gizlilik Politikası" linki görünür ve dokununca kortagel.com/privacy açılır.
  Kaynak: bugs.md "Overflows that widget tests don't show"; PR #37, #47
- [ ] **UI-02** · P1 · Satırlarda tek esnek çocuk
  Adımlar: 1) de/ru'da bölüm başlıkları (AÇTIĞIM MAÇLAR, DİĞER AÇIK MAÇLAR, YAKLAŞAN MAÇLAR), alt menü etiketleri (tek satır), oyuncu kartı, açık maç kartı, profil satırları.
  Beklenen: Başlık yarıda kesilmez; eylem linki doğal genişlikte.
  Kaynak: bugs.md; PR #37
- [ ] **UI-03** · P1 · Kaydırınca görünen taşma ve sheet altları
  Adımlar: 1) Her ekranı sonuna kadar kaydır 2) İstek, filtre (Açık Maçlar dahil), sıralama, maç yönetimi, dil sheet'leri.
  Beklenen: Taşma yok; sheet alt butonu sistem gezinme çubuğunun arkasında kalmaz.
  Kaynak: bugs.md "Bottom Sheet 'Send Request' Button Hidden…"
- [ ] **UI-04** · P2 · Açık maç kartı ve başarı ızgarası
  Beklenen: "Bottom overflowed by 3.0 pixels" yok; başlıklar satır sınırında kesilir.
  Kaynak: bugs.md "Lobby Card Bottom Overflow", "Achievements Page Grid Overflow"
- [ ] **UI-05** · P2 · Uzun ad ve konum
  Beklenen: Kartlarda üç noktayla kesilir, düzen bozulmaz.
  Kaynak: genel
- [ ] **UI-06** · P1 · Yeni arama alanları 360dp, Almanca
  Adımlar: 1) W 360×740, Almanca: Rakip Bul arama kutusu ("Nach Name oder Ort suchen…") ve uzun bir kelime yaz 2) Başlık "{n} SPIELER IN DER NÄHE" + "Karte" 3) Uçak modunda sayfa sonu hata satırı + "Erneut versuchen" 4) Mesajlar araması ("Nach Name oder Nachricht suchen…") ve "Ungelesen / Matchpartner" çipleri.
  Beklenen: Taşma yok; ipucu gerekirse üç noktayla kesilir; X butonu görünür kalır.
  Kaynak: PR #44; bugs.md "Overflows that widget tests don't show"

### 3.16 Gizlilik: Clarity onayı, geri çekme, kullanıcı değişimi, maskeleme (PRIV)

- [ ] **PRIV-01** · P0 · Onay penceresi Rakip Bul turundan sonra, bir kez
  Adımlar: 1) Yeni hesapla AND'de ilk girişte Rakip Bul turunu "Anladım!" ile kapat.
  Beklenen: "Uygulamayı geliştirmemize yardım eder misiniz?" — "İzin ver" / "Hayır, teşekkürler"; cevap sonrası aynı hesapta tekrar çıkmaz; web'de hiç çıkmaz.
  Kaynak: ADR-017; PR #19; `main_shell.dart:98-102`
- [ ] **PRIV-02** · P0 · "Hayır" → kayıt yok
  Beklenen: Clarity panelinde o saatte oturum yok.
  Kaynak: ADR-017
- [ ] **PRIV-03** · P1 · "İzin ver" → kayıt oluşur, maskeli
  Adımlar: 1) İzin ver, 2–3 ekran gez 2) 30 dk – 2 saat sonra Clarity → Recordings.
  Beklenen: Oturum listelenir; tüm ekranlar maskeli (Strict).
  Kaynak: ADR-017; PR #19
- [ ] **PRIV-04** · P0 · Geri çekme anında durdurur
  Adımlar: 1) Profil → "Gizlilik ve Güvenlik" → "Uygulamayı geliştirmeye yardım et" kapat 2) Hemen çık, kullanmaya devam et.
  Beklenen: Kayıt hemen durur; anahtar kapalı kalır; tekrar açınca yeniden başlar.
  Kaynak: PR #33; ADR-017
- [ ] **PRIV-05** · P0 · Başka hesap = yeniden sorulur
  Adımlar: 1) A "İzin ver" 2) Çıkış 3) B ile giriş 4) Ayrıca: onay "evet"ken atılabilir hesabı sil, aynı cihazda yeni hesapla gir.
  Beklenen: 3) ve 4)'te pencere yeniden çıkar; A'nın onayı B'yi kapsamaz. Girişli kullanıcı çevrimdışı soğuk açılışta onayını korur.
  Kaynak: PR #33; ADR-017
- [ ] **PRIV-06** · P0 · Maskeleme her yerde (Clarity panelinde)
  Adımlar: 1) Bir oturumda profil, harita, bildirimler, açık maç notu, Açık Maçlar sekmesi, arama, sheet'ler ve diyaloglardan geç 2) Panelde izle.
  Beklenen: Kişisel bilgi her yerde maskeli. (PR #33 cihazda doğrulanmadan kaldı.)
  Kaynak: PR #33 "Not verified"
- [ ] **PRIV-07** · P1 · Gizlilik politikası
  Adımlar: 1) "Gizlilik ve Güvenlik" → "Gizlilik politikasını oku" 2) kortagel.com/privacy.
  Beklenen: Sayfa açılır; Clarity ve veri listesi doğru (TR+EN); kişisel numara/adres yok.
  Kaynak: PR #14, #19, #25
- [ ] **PRIV-08** · P2 · Analytics kullanıcı kimliği
  Beklenen: DebugView'da user id Supabase uuid'i; e-posta/telefon yok; Clarity kayıtları hesaba bağlı değil.
  Kaynak: PR #9; ADR-017
- [ ] **PRIV-09** · P2 · Herkese açık alanlarda kişisel bilgi
  Beklenen: Play geliştirici bilgisi, web gizlilik/silme sayfaları, mağaza görselleri: kişisel ad/telefon/adres yok; yalnız destek e-postası.
  Kaynak: PR #25; key_facts → Play developer profile

### 3.17 Analytics olayları (ANA)

Firebase DebugView açık, **Android debug modu** (web'de olay yok). Parametreler key_facts → Analytics tablosunda.

- [ ] **ANA-01** · P1 · Kayıt hunisi
  Beklenen: `otp_requested`(flow=signup) → `otp_verified` → `sign_up`(method=email_otp).
  Kaynak: PR #9
- [ ] **ANA-02** · P1 · Dönen kullanıcı "Başla" ile → `login`
  Beklenen: `otp_requested`, `otp_verified`, ardından `login` (sign_up değil).
  Kaynak: PR #10
- [ ] **ANA-03** · P1 · İş olayları (FLOW, LOB, MSG, RES sırasında)
  Beklenen: `match_requested`(format, opponent_type=registered), `match_request_responded`(accepted/declined), `lobby_created`, `lobby_joined`(source=list/link), `result_submitted`(opponent_type, outcome), `result_confirmed`, `result_disputed`, `message_sent`, `share`. Parametreler kanonik (Türkçe veri değeri), yerelleştirilmiş etiket değil.
  Kaynak: PR #9, #12; key_facts → Analytics
- [ ] **ANA-04** · P2 · Push ve davet olayları
  Beklenen: `push_permission`, `push_opened`, `lobby_link_opened`.
  Kaynak: PR #12, #13
- [ ] **ANA-05** · P1 · Analytics hiçbir akışı bozmaz
  Adımlar: 1) Web'de (Firebase yok) giriş, liste, istek, mesaj, açık maç akışları.
  Beklenen: Gecikme/hata yok.
  Kaynak: PR #9
- [ ] **ANA-06** · P2 · Ekran görüntülemeleri
  Beklenen: Gezintide `screen_view`.
  Kaynak: PR #3

### 3.18 Hesap silme (DEL)

> **Yalnız atılabilir `+` alias hesabıyla.** Gerçek hesabı silme.

- [ ] **DEL-01** · P0 · Silme penceresi ve onay kelimesi
  Adımlar: 1) Profil → "Hesabı sil" 2) Metni oku 3) "ONAYLAA", "SIL" yaz 4) "onayla" (küçük harf) ve " ONAYLA " yaz. (İngilizce arayüzde kelime DELETE, Almanca LÖSCHEN.)
  Beklenen: 2) Kalıcı silme, maç/mesaj/bildirim silinmesi, bekleyen maçların ve açtığın açık maçların iptali ve diğer oyunculara haber verileceği yazar. 3) "Hesabımı kalıcı olarak sil" pasif. 4) Aktif (büyük/küçük harf ve baştaki/sondaki boşluk önemsiz).
  Kaynak: PR #14; ADR-014; `delete_account_dialog.dart:37-39`
- [ ] **DEL-02** · P0 · Silme sonrası açılış ekranı
  Beklenen: Yerel çıkış, açılış ekranı; aynı e-postayla "Giriş yap" → "hesap bulunamadı"; `account_deleted` olayı.
  Kaynak: PR #14
- [ ] **DEL-03** · P0 · RPC canlıda var ve veri gerçekten silindi
  Ön koşul: silmeden önce hesabın uuid'ini not et; hesapta açık maç, maç, mesaj, bildirim, push token olsun.
  Adımlar: 1) Sil 2) Supabase SQL editor'de **yalnız SELECT**: `matches` (player1/player2), `messages`, `notifications`, `reviews`, `push_tokens`, `profiles`, `lobbies` sayımları.
  Beklenen: Silme "Hesap silinemedi…" vermeden biter; sayımların hepsi 0. "Hesap silinemedi" çıkarsa `delete_my_account` canlıda yoktur → sürümü engeller.
  Kaynak: key_facts → Account deletion; ADR-014; `data_service.dart:359-370`
- [ ] **DEL-04** · P1 · Diğer oyunculara etkisi
  Beklenen: Silinenin açık maçı kapanır, bekleyen istekçilere bildirim (sunucu metni: "Maç Kapandı"); gelecek maçlardaki rakiplere iptal bildirimi (Türkçe); silinenin maçları rakibin Sonuçlarım'ından da kalkar (beklenen); rakibin NTRP'si değişmez.
  Kaynak: ADR-014; `docs/migrations/2026-10-31_delete_account.sql`
- [ ] **DEL-05** · P1 · Silinen kullanıcı listede ve sohbette
  Beklenen: Rakip Bul'da yok; karşı tarafın Mesajlar listesinde o konuşma kalkar (profili olmayan kişi atlanır, alınan/gönderilen mesajlar silinir). Farklıysa not et.
  Kaynak: ADR-014; `data_service.dart:569-574`
- [ ] **DEL-06** · P1 · Ağ yokken silme
  Beklenen: "Hesap silinemedi. Lütfen tekrar dene; sorun sürerse support@kortagel.com adresine yaz."; hesap girişli ve sağlam.
  Kaynak: `app_tr.arb` `errorDeleteAccount`
- [ ] **DEL-07** · P1 · Web silme talebi ve gizlilik sayfaları
  Adımlar: 1) kortagel.com/delete-account/ ve kortagel.com/privacy/.
  Beklenen: Açılır (Play "Veri silme" URL'si); e-postayla talep yolu yazılı.
  Kaynak: PR #14

### 3.19 Web / PWA (WEB)

- [ ] **WEB-01** · P0 · kortagel.com yüklenir
  Adımlar: 1) https://kortagel.com 2) https://www.kortagel.com 3) https://rallymatch.web.app.
  Beklenen: Üçü de uygulamayı açar (www apex'e yönlenir); başlık "Korta gel!"; SSL geçerli.
  Kaynak: PR #8; key_facts → Web hosting
- [ ] **WEB-02** · P0 · Reklam engelleyiciyle açılış
  Adımlar: 1) uBlock/AdBlock (gstatic engelli) ile aç.
  Beklenen: En geç ~5 sn'de açılır; splash'ta takılmaz.
  Kaynak: PR #5; CLAUDE.md → Web / PWA
- [ ] **WEB-03** · P1 · Yenileme ve derin bağlantı
  Adımlar: 1) /home, /l/<id>, /privacy için F5 2) Geri/ileri.
  Beklenen: 404 yok; oturum korunur.
  Kaynak: PR #6, #12
- [ ] **WEB-04** · P1 · "Ana ekrana ekle" banner'ı (Chrome/Edge/Android tarayıcı)
  Adımlar: 1) Yüklü olmayan tarayıcıda giriş yap 2) Alt menü üstündeki banner 3) "Ekle" 4) Başka profilde "Kapat".
  Beklenen: "Korta gel! uygulamasını yükle"; Ekle yükleme diyaloğunu açar; Kapat sonrası bir daha çıkmaz; yüklüyken ve native Android uygulamasında yok.
  Kaynak: PR #5
- [ ] **WEB-05** · P2 · iOS Safari yönergesi
  Beklenen: "Ana ekrana ekle" ve üç adım + "Tamam".
  Kaynak: PR #5
- [ ] **WEB-06** · P2 · PWA kimliği
  Beklenen: Ad "Korta gel!", lacivert-altın armalı ikon, favicon ve link önizlemesi doğru.
  Kaynak: PR #7, #8
- [ ] **WEB-07** · P2 · Web'de Firebase/Clarity/push yok
  Beklenen: Konsolda yakalanmamış hata yok; Clarity penceresi ve push izni çıkmaz.
  Kaynak: ADR-017; key_facts
- [ ] **WEB-08** · P0 (OTP geçişinde) · Web build'i güncel mi
  Adımlar: 1) Hard refresh (Ctrl+Shift+R) 2) OTP kutularını say.
  Beklenen: Supabase ayarıyla eşleşir. Açık sekme / yüklü PWA eski 8 kutulu build'i tutabilir — kapat-aç, gerekirse site verisini temizle.
  Kaynak: key_facts → Email
- [ ] **WEB-09** · P1 · Deploy sonrası önbellek
  Beklenen: Normal yenilemede yeni sürüm gelir.
  Kaynak: PR #6
- [ ] **WEB-10** · P2 · Panoya kopyalama (masaüstü)
  Beklenen: Açık maç "Davet et" mailto açmaz, panoya kopyalar ve bilgi gösterir.
  Kaynak: PR #12
- [ ] **WEB-11** · P2 · Tarayıcı çeşitliliği
  Adımlar: 1) Chrome, Safari, Firefox masaüstü; Chrome Android; Safari iOS.
  Beklenen: Giriş, liste, sohbet, açık maç linki çalışır; harita karoları yüklenir.
  Kaynak: genel

### 3.20 Çıkış, oturum, farklı kullanıcı (SESS)

- [ ] **SESS-01** · P0 · Çıkış yap
  Adımlar: 1) Profil → "Çıkış Yap" 2) Geri tuşu.
  Beklenen: Açılış ekranı; geri tuşu içeri sokmaz; push token silinir (NOT-06); Clarity onayı sıfırlanır (PRIV-05).
  Kaynak: PR #13, #33
- [ ] **SESS-02** · P0 · Başka hesapla giriş: önceki kullanıcının verisi yok
  Adımlar: 1) A ile giriş; Rakip Bul'da arama yap, Mesajlar/Bildirim/MAÇLARIM'a bak 2) Çıkış 3) B ile giriş, aynı yerlere bak.
  Beklenen: B'de A'nın mesajı, bildirimi, maçı, profili, rozeti, araması yok; rozetler B'ye göre; Rakip Bul'da B kendini görmez ama A listede görünür. Dil, tema ve (bellekteki) bildirim tercihleri cihaza aittir, kalabilir.
  Kaynak: bugs.md "Profile … hardcoded"; PR #33
- [ ] **SESS-03** · P1 · Soğuk açılışta oturum korunur
  Adımlar: 1) Girişliyken uygulamayı kapat-aç; telefonu yeniden başlat; uçak modunda aç.
  Beklenen: OTP istemeden ana ekran; Clarity onayı korunur.
  Kaynak: PR #33
- [ ] **SESS-04** · P2 · Başka cihazda çıkış
  Adımlar: 1) Aynı hesap iki cihazda 2) Birinde çıkış.
  Beklenen: Diğeri ya çalışmaya devam eder ya da açılışa atılır; hata döngüsü yok (gözlemi not et).
  Kaynak: PR #33
- [ ] **SESS-05** · P1 · Arka plandan dönüş
  Adımlar: 1) 5 dk arka plan 2) Geri getir.
  Beklenen: Veriler hemen yenilenir; arka planda yoklama durur.
  Kaynak: bugs.md "Match Requests Never Reach…"; `main_shell.dart:70-82`
- [ ] **SESS-06** · P0 · Sohbet önbelleği kullanıcıya özel
  Ön koşul: 3 hesap; A–C ve B–C arasında ayrı yazışmalar.
  Adımlar: 1) Aynı cihazda A ile giriş, C sohbetini aç, yukarı kaydırıp eski mesajları yükle 2) Çıkış (uygulamayı kapatmadan) 3) B ile giriş, C sohbetini aç.
  Beklenen: B yalnız B–C mesajlarını görür; A–C mesajlarından hiçbiri yok, kısa süreliğine bile görünmez; rozetler B'ye göre.
  Kaynak: PR #44; `data_service.dart:407-422`

### 3.21 Ağ hatası ve çevrimdışı (NET)

- [ ] **NET-01** · P0 · Çevrimdışı açılış
  Adımlar: 1) Ağı kes, girişli uygulamayı aç 2) Ağı aç.
  Beklenen: Sonsuz yükleme ve çökme yok; ağ gelince ≤10 sn'de veriler gelir.
  Kaynak: ADR-008; bugs.md emülatör DNS notu
- [ ] **NET-02** · P1 · Ağ yokken her yazma işlemi hata verir
  Adımlar: 1) Ağı kes: istek gönder, mesaj at, Kabul Et, profil kaydet, açık maç oluştur/katıl, sonuç kaydet.
  Beklenen: Her biri yerelleştirilmiş hata; başarı mesajı yok; ağ gelince tekrar denenebilir.
  Kaynak: bugs.md "Never `catch (_) {}`…"
- [ ] **NET-03** · P2 · Yavaş ağ
  Beklenen: Yükleme göstergeleri; butonlar yüklenirken pasif, çift gönderim yok.
  Kaynak: genel
- [ ] **NET-04** · P1 · Sayfa yüklenirken ağ kopması
  Adımlar: 1) Rakip Bul'da sonraki sayfa yüklenirken (ya da ilk açılışta) ağı kes 2) Ağı aç, "Tekrar dene".
  Beklenen: Liste altında hata metni + "Tekrar dene"; mevcut kartlar kalır; tekrar denemede devam eder, kopya kart yok.
  Kaynak: PR #44; `match_screen.dart:286-300`
- [ ] **NET-05** · P2 · Kod gönderme ağ hatasında
  Beklenen: "Bir şeyler yanlış gitti. Lütfen tekrar deneyin." benzeri; ham sunucu metni yok.
  Kaynak: PR #31

### 3.22 Ölçek kontrolleri, ağ düzeyinde (SCALE)

> Canlıda 1000+ satır yok; bu testler istek biçimini DevTools (W) ile doğrular. Sayfa boyutlarını kodda değiştirme.

- [ ] **SCALE-01** · P2 · Oyuncu sayfaları 20'şer
  Ön koşul: ≥21 tamamlanmış profil; yoksa "denenmedi (yetersiz veri)".
  Adımlar: 1) DevTools Network açık Rakip Bul 2) Aşağı kaydır.
  Beklenen: `list_players` istekleri `p_limit` 20, ikincisi `p_offset` 20; toplamdan sonra istek yok.
  Kaynak: PR #44
- [ ] **SCALE-02** · P2 · Arama tek istek
  Adımlar: 1) Network açıkken "azerbaijan" yaz.
  Beklenen: Yazı bitince tek `list_players` isteği (`p_query` + `p_location_codes` içinde AZ).
  Kaynak: PR #44
- [ ] **SCALE-03** · P2 · Yoklama ve veri kullanımı
  Adımlar: 1) Uygulamayı 2 dk açık bırak; sonra bir sohbeti açık bırak.
  Beklenen: ~10 sn'de bir `my_conversations` + bildirim/maç/açık maç (lobbies) sorguları; açık sohbette ~4 sn'de bir yalnız o sohbetin son 50 mesajı (tüm geçmiş değil); bildirim sorgusu `limit=50`.
  Kaynak: PR #44

### 3.23 Play / Android'e özel (ANDR)

- [ ] **ANDR-01** · P0 · Play'den kurulu sürümde Firebase 403 yok
  Adımlar: 1) Alpha linkinden kur 2) `adb logcat | grep -i "403\|API_KEY"` veya DebugView.
  Beklenen: `API_KEY_ANDROID_APP_BLOCKED` yok; olaylar DebugView'a düşer; push token alınır. 403 varsa Play app-signing SHA-1'i Android API anahtarında eksik.
  Kaynak: key_facts → Firebase/Google Cloud; CLAUDE.md
- [ ] **ANDR-02** · P0 · Boş ekran yok (duplicate-app)
  Beklenen: Temiz kurulumda uygulama açılır, beyaz ekranda kalmaz.
  Kaynak: bugs.md "Blank screen on Android…"
- [ ] **ANDR-03** · P2 · Uygulama kimliği
  Beklenen: Ad "Korta gel!", lacivert-altın arma ikonu (adaptif dahil), paket `com.kortagel.app`.
  Kaynak: PR #7, #8, #15
- [ ] **ANDR-04** · P2 · Bildirim ikonu
  Beklenen: Durum çubuğunda beyaz tenis topu, lacivert vurgu.
  Kaynak: PR #13
- [ ] **ANDR-05** · P0 · Eski build → yeni build güncellemesi
  Adımlar: 1) Önceki Alpha kurulu ve girişliyken Play'den güncelle.
  Beklenen: Oturum, dil, tema korunur; OTP geçiş sürümünde AUTH-12 geçerli.
  Kaynak: PR #41; key_facts
- [ ] **ANDR-06** · P2 · Sistem geri tuşu
  Beklenen: Sheet kapanır; ana sekmede uygulamadan çıkar; OTP/sihirbazda davranışı not et.
  Kaynak: genel
- [ ] **ANDR-07** · P2 · Klavye ve yatay ekran
  Beklenen: Sheet butonları klavye/gezinme çubuğunun arkasında kalmaz; yatayda çökme yok.
  Kaynak: bugs.md "Bottom Sheet… Hidden by Nav Bar"

### 3.23a Engelleme, şikâyet, Kullanım Şartları (MOD)

Play'in kullanıcı içeriği (UGC) kuralları için. İki test hesabı (A, B) gerekir; ikisinin de profili tamamlanmış olmalı.

- [ ] **MOD-01** · P0 · Kullanım Şartları onayı ⚠️
  Adımlar: 1) Yeni hesapla kayıt ol, son adıma gel 2) Şartlar kutusunu işaretlemeden bitirmeyi dene 3) İşaretle, bitir 4) Eski bir hesapla (onayı olmayan) giriş yap.
  Beklenen: 2) Bitir pasif. 3) Ana sayfa açılır; Supabase'de `profiles.terms_accepted_at` dolu. 4) Ana sayfadan önce bir kez Şartlar kartı çıkar; kutu işaretlenmeden "Devam" pasif; işaretleyip "Devam"a basınca ana sayfa açılır ve kart bir daha çıkmaz. Kart ve açılış ekranındaki "Kullanım Şartları" / "Gizlilik Politikası" linkleri kortagel.com/terms ve /privacy'yi açar.
  Kaynak: PR #56; `app_router.dart` (`ProfileGate`), `terms_consent.dart`
- [ ] **MOD-02** · P0 · Engelle ve etkisi ⚠️
  Adımlar: 1) A, B'nin profilinde ⋮ → Engelle → onayla 2) A: Rakip Bul ve Mesajlar 3) B: Rakip Bul, Mesajlar; B, A'ya mesaj / maç isteği göndermeyi dene 4) A: Profil → Gizlilik ve Güvenlik → Engellenen kullanıcılar.
  Beklenen: 1) "Engellendi: B" bildirimi; aralarındaki bekleyen istekler iptal. 2) B listede ve gelen kutusunda yok. 3) A görünmez; gönderim "Bu oyuncu müsait değil." hatası verir (kimin engellediği söylenmez). 4) B listede, "Engeli kaldır" çalışır ve B geri gelir.
  Kaynak: PR #57/#58, ADR-019; `block_user.dart`, `docs/migrations/2026-12-13_blocks.sql`
- [ ] **MOD-03** · P1 · Engelli sohbet
  Adımlar: A ile B'nin açık sohbetinde A ⋮ → Engelle.
  Beklenen: Mesaj geçmişi yerinde kalır; yazma alanının yerine "B engellendi" + "Engeli kaldır" çubuğu gelir.
- [ ] **MOD-04** · P0 · Oyuncu ve mesaj şikâyeti ⚠️
  Adımlar: 1) A, B'nin profilinde ⋮ → Şikâyet et → sebep seç, açıklama yaz, gönder 2) A, sohbette B'den gelen bir mesaja uzun bas → Mesajı şikâyet et 3) A kendi mesajına uzun bas.
  Beklenen: 1) Sebep seçilmeden Gönder pasif; gönderince "Teşekkürler, inceleyeceğiz." ve "B ayrıca engellensin mi?" sorusu. 2) Sheet mesaj alıntısıyla açılır. 3) Şikâyet seçeneği yok. Supabase → Table editor → `reports`'ta iki satır (`status = open`; mesaj şikâyetinde `message_text` gerçek mesaj metni).
  Kaynak: PR #58, ADR-020; `report_user.dart`, `docs/migrations/2026-12-13_reports.sql`
- [ ] **MOD-05** · P1 · Açık maç şikâyeti
  Adımlar: B'nin açık maçının davet linkini A açar → Şikâyet et.
  Beklenen: Gönderilir; `reports.lobby_id` dolu, `reported_id` = B. Kendi maçında düğme görünmez.

### 3.24 Sürüm öncesi kontrol listesi (REL)

- [ ] **REL-01** · P0 · Sürüm numarası
  Beklenen: `pubspec.yaml` `version` ve `+N` Play'deki son yüklemeden büyük (Play aynı versionCode'u reddeder). Not: Play'deki son yükleme 10; main `1.0.0+11` — bu build `+11`, sonraki en az `+12`.
  Kaynak: key_facts → Uploading
- [ ] **REL-02** · P1 · Sürüm notları ve iddiaları
  Beklenen: `docs/release_notes/<sürüm>.txt` var (en-US + tr-TR, her biri <500 karakter); her madde için ilgili senaryo geçti: 1.0.0-6 → 12 dil (LANG-02/03), Arapça RTL (LANG-04), dünya çapında konum + haritada doğru yer (LOC-04, LOC-10), küçük ekran düzeltmeleri (UI-01..03); 1.0.0-7 → 6 haneli kod ve "eski sürüm 8 hane istiyorsa güncelleyin" (AUTH-03, AUTH-12) ve sayfalama (FIND, MSG, NOT); 1.0.0-8 → sade açılış ekranı ve tıklanabilir Gizlilik Politikası linki (UI-01, açılış ekranı senaryoları); 1.0.0-9 (PR #50) → gelen kutusu Türkçe arama (MSG-06), geçmiş saat engeli (REQ-03, LOB-02), Sonuç Kaydet'te rakip boş başlar (RES-07), Onayla/İtiraz Et sonrası butonlar dönmez (FLOW-03/04). 1.0.0-10 (PR #53) → "Maç Başlat" yeni düzeni, kort açılır listesi ve kort tipi (REQ-08). 1.0.0-11 (PR #56, #58) → engelleme (MOD-02/03), şikâyet (MOD-04/05), Kullanım Şartları onayı (MOD-01).
  Kaynak: PR #35, #39, #43, #48, #50, #53, #56, #58
- [ ] **REL-03** · P0 · Supabase migration'ları canlıda
  Beklenen: `docs/migrations/` dosyaları uygulanmış: push_tokens, notify_requester, delete_account (`delete_my_account` — panelde Database → Functions'ta görün), lobby_v2, scalable_lists (`list_players`, `my_conversations`, `fold_tr`), match_court_type, terms_accepted_at, blocks (+ blocks_verify: OK), reports (+ reports_verify: OK) — son dördü 2026-12-13'te uygulandı; no_lobi_wording (2026-12-26), lobby_players_needed (2026-12-27, `lobbies.players_needed` + `lobbies_players_needed_check`) ve court_city (2026-12-27, `lobbies.city`, `matches.city`, `city_key`, `court_suggestions` + açık maç şehir doldurma) uygulandı; reword_old_lobi_notifications (2026-12-27, yalnız veri: 10 eski katılma isteği bildirimi; `SELECT count(*) FROM notifications WHERE title ILIKE '%lobi%' OR body ILIKE '%lobi%'` → 0 (1.0.0 (11) ve öncesi yeni "… lobine katılmak istiyor" satırı yazabilir; o zaman script yeniden çalıştırılır), yedek `notifications_lobi_backup_20261227` 2027-01-31'e kadar silinmeli) uygulandı; DDL sonrası `NOTIFY pgrst, 'reload schema'`.
  Kaynak: CLAUDE.md (Supabase Column Checklist); PR #13, #14, #44
- [ ] **REL-04** · P0 · OTP ayarı eşleşiyor
  Beklenen: Build'in kutu sayısı (`_codeLength`, şu an 6) = Supabase Email OTP length (6); web (kortagel.com) da aynı build'den deploy edilmiş — canlı sitede giriş ekranı "6 haneli kod" diyor.
  Kaynak: PR #41; key_facts → Email
- [ ] **REL-05** · P1 · E-posta şablonları
  Beklenen: "Confirm sign up" ve "Magic link or OTP" şablonlarında `{{ .Token }}` var, `{{ .ConfirmationURL }}` yok; SMTP açık, gönderen `noreply@kortagel.com`.
  Kaynak: bugs.md "OTP emails only deliver…"; key_facts → Email
- [ ] **REL-06** · P2 · E-posta teslimi
  Beklenen: Resend → Domains: kortagel.com Verified, takip kapalı; Gmail "Show original": spf/dkim/dmarc=pass; 2 hafta temiz rapordan sonra DMARC `p=quarantine` düşünülebilir.
  Kaynak: bugs.md "Login code lands in Junk"
- [ ] **REL-07** · P1 · Push altyapısı
  Beklenen: Edge function `push` dağıtılmış, "Verify JWT" kapalı, secret'lar tanımlı, iki Database Webhook (notifications, messages) aktif; FLOW-01 push'u geldi.
  Kaynak: key_facts → Push
- [ ] **REL-08** · P1 · İmza anahtarları
  Beklenen: Android API anahtarı debug + upload + Play SHA-1'lerini içerir; `https://kortagel.com/.well-known/assetlinks.json` JSON döner ve Play SHA-256'sını içerir.
  Kaynak: key_facts → API key restrictions, Lobby invite links
- [ ] **REL-09** · P2 · Gizlilik politikası ve Data safety
  Beklenen: Clarity/Firebase ifadesi doğru; Data safety formu gerçek davranışla uyumlu.
  Kaynak: ADR-017; key_facts
- [ ] **REL-10** · P0 · CI ve yerel kontroller
  Beklenen: `flutter analyze` temiz, `flutter test` hepsi geçer; `flutter build web --release` başarılı.
  Kaynak: PR #28; bugs.md "flutter build web fails…"
- [ ] **REL-11** · P2 · Supabase/Resend planı
  Beklenen: Free plan sınırları (5 GB egress, 500 MB DB, otomatik yedek yok, 1 hafta hareketsizlikte duraklatma) yetiyor; gerekiyorsa Supabase Pro planlandı. Resend 2026-12-15'te Pro'ya geçti (günlük limit yok, ayda 50.000).
  Kaynak: key_facts → Supabase
- [ ] **REL-12** · P1 · Web deploy
  Beklenen: `flutter build web --release && firebase deploy --only hosting` yapıldı; WEB-01…03 geçti; Supabase Site URL / Redirect URL'leri tanımlı.
  Kaynak: key_facts → Web hosting
- [ ] **REL-13** · P1 · Test verisi temizliği
  Beklenen: Test açık maçları kapatıldı, atılabilir hesap silindi; gerçek kullanıcılara test mesajı/isteği/sonucu gitmedi; `profiles_location_backup_20261206` 2027-01-31'e kadar silinecek.
  Kaynak: key_facts → Profile location backfill

---

## 4. Bilinen açık konular / şu an beklenen davranışlar (hata olarak açma)

**Dil ve çeviri**
- Bildirim başlık/gövdesi DB'ye Türkçe yazılır (uygulama ve n8n); İngilizce vb. kullanıcılar da Türkçe görür (ADR-011). Aynı şekilde eski misafir kayıtlarında "Misafir Oyuncu".
- en ve tr dışındaki 10 dilin çevirisi **makine çevirisi**; yerel konuşur incelemesi bekliyor.
- Şehir araması yalnız Latin harfle çalışır ("Москва", "دبي" bulunmaz).
- Harita oyuncu kartı RTL'de cihazda hiç görülmedi (LOC-13).

**Giriş / e-posta**
- OTP 8→6 geçişi: Play'de 1.0.0 (6) ve öncesi 8 kutu, main ve 1.0.0 (7)+ 6 kutu. Flip'ten sonra eski build'ler giriş yapamaz; yerel 6 kutulu build sunucu 8'deyken giriş yapamaz. Sunucu 2026-12-12'den beri 6; açık kalmış bir sekme ya da kurulu PWA önbellekteki 8 kutulu sürümü yeniden yüklenene kadar gösterebilir.
- Kodlar Gereksiz/Junk'a düşebilir (DMARC 2026-12-06'da eklendi; itibar oluşuyor). Resend 2026-12-15'ten beri Pro: günlük limit yok, ayda 50.000.
- Web'de **Firebase anahtarı yok** (tarayıcı anahtarı 2026-09-21'de silindi; web'de analytics yok); iOS anahtarı da silindi, iOS uygulaması yok. Push ve Clarity yalnız Android.

**Maç sonucu**
- Sonuç onay/itiraz bildirimini n8n yazar; canlıda çalışıp çalışmadığı repodan doğrulanamıyor (FLOW-03).
- Sonucu girene onay/itiraz bildirimi gitmez; `result_status` uygulamada gösterilmez; itirazlı sonuç istatistiklerde kalır; çözüm akışı yok. "Skor Talepleri" Sonuçlarım'ı açar.
- Skor kuralı denetimi yok (9–0, 6–6 kabul).
- Adı boş misafir rakibin adı telefon numarası olarak saklanır ve gösterilir.
- NTRP yalnız 4 değer alır; maç sonucu NTRP'yi değiştirmez; "Galibiyet" sıralamasının dayandığı `win_rate`'i güncelleyen bir mekanizma doğrulanmadı.

**Liste / istek / açık maç**
- Rakip Bul varsayılan sıralaması "Mesafe" aslında NTRP yakınlığıdır; filtre sheet'indeki "Mesafe (km)" hiçbir şey yapmaz.
- Seviye filtresinde ve açık maç seviyesinde "Uzman" yok; Uzman (5.5) her yerde "İleri Seviye" görünür.
- Aynı oyuncuya çift istek yalnız aynı oturumda Rakip Bul kartında engellenir; sunucuda engel yok.
- Çiftlerde partner kaydedilmez (`matches`'te sütun yok); açık maça katılım her zaman `format = singles` olarak yazılır; spor türü maça kaydedilmez.
- Kort adı serbest yazılır; Öneri ve "Şehir" filtresi `court_suggestions()` migration'ına bağlıdır (2026-12-27_court_city_applied.sql, 2026-12-27 uygulandı; LOB-20..23). Şehir oluşturulurken dondurulur (oyuncu sonra taşınırsa eski maç eski şehirde kalır); şehri boş maçlar yalnız "Tümü"de görünür; öneri yalnız ≥2 farklı oyuncunun kullandığı başkalarının kortlarını gösterir. Haritanın kendi marker listesi bu kapsamda değil.
- Açık maç davet linki önizlemesi WhatsApp'ta geneldir. Zamanı geçen açık maç otomatik kapanmaz, yalnız listeden filtrelenir.

**Veri / ölçek**
- PR #44 sonrası okunmamış rozet, okuma/gönderme sonrası **canlı denenmedi** (MSG-04).
- Kısa sohbet kenar durumu: ilk sayfa ekranı doldurmuyorsa eski sayfa yüklenmez.
- `matches` hâlâ sınırsız ve artan sırada çekilir; kullanıcı başına 1000+ maçta sorun.
- Realtime yok: 4–10 sn gecikme normal. Free planda otomatik yedek yok.
- Bildirim tercihleri yalnız bellekte; push'u etkilemez.
- Başarılar ve İtibar ekranları (ve profil menüsündeki alt yazıları) statik demo verisi.
- Çözülemeyen eski konumlar haritada marker'sız kalır.

**Canlıda doğrulanmamış**
- ADR-014 güncellendi (2026-12-12): `delete_my_account` canlıda var. DEL-03 yine de silmenin uçtan uca çalıştığını doğrular.
- Clarity maskelemesi cihazda doğrulanmadı (PRIV-06); iOS'ta Clarity hiç çalıştırılmadı.

---

## 5. Sonuç kaydı şablonu

| Alan | Değer |
|---|---|
| Tarih | |
| Sürüm (`pubspec` + Play'deki) | 1.0.0 (N) |
| Kapsam | Duman testi / Tam (P0+P1) / Tam + P2 |
| Test eden | |
| Cihaz(lar) / Android sürümü | |
| Web adresi / tarayıcı | |
| Supabase OTP uzunluğu / uygulama kutu sayısı / geçiş aşaması | |
| n8n sonuç-onay workflow'u çalışıyor mu | |
| Kullanılan test hesapları (e-posta yazma; A, B, C…) | |
| Genel sonuç | Geçti / Koşullu geçti / Kaldı |

**Bölüm özeti**

| Bölüm | Toplam | Geçti | Kaldı | Denenmedi |
|---|---|---|---|---|
| AUTH | 13 | | | |
| SIGNUP | 10 | | | |
| PROF | 10 | | | |
| LOC | 13 | | | |
| FIND | 15 | | | |
| FLOW | 4 | | | |
| REQ | 7 | | | |
| RES | 6 | | | |
| LOB | 19 | | | |
| LINK | 8 | | | |
| MSG | 10 | | | |
| NOT | 10 | | | |
| LANG | 11 | | | |
| THEME | 5 | | | |
| UI | 6 | | | |
| PRIV | 9 | | | |
| ANA | 6 | | | |
| DEL | 7 | | | |
| WEB | 11 | | | |
| SESS | 6 | | | |
| NET | 5 | | | |
| SCALE | 3 | | | |
| ANDR | 7 | | | |
| REL | 13 | | | |
| **Toplam** | **207** | | | |

**Kalan / bulunan hatalar**

| ID | Cihaz | Ne oldu (adımlar, ekran görüntüsü) | Önem (Engelleyici / Orta / Düşük) | Hata no / PR |
|---|---|---|---|---|
| | | | | |

**Karar:** ☐ Yayınla  ☐ Düzeltip yeniden test et  ☐ Beklet — Not:

---

## Sonuç: 2026-12-15 (production öncesi duman testi, kısmi)

| Alan | Değer |
|---|---|
| Tarih | 2026-12-15 |
| Sürüm | 1.0.0 (11), Play Alpha (telefon) + main'den release APK (emülatör, aynı uygulama kodu) |
| Kapsam | Duman testi (kısmi) + MOD |
| Cihaz(lar) | A = Samsung SM-S938B, Play'den kurulu · B = Android emülatörü (API 37) |
| Test eden | Uygulama sahibi + Claude (DB ve log kontrolü) |
| Web adresi / tarayıcı | — (web senaryoları denenmedi; kortagel.com yalnız `curl` ile: açılıyor, "6 haneli kod") |
| OTP | Supabase 6 / uygulama 6 / canlı web "6 haneli kod" |
| n8n sonuç-onay workflow'u çalışıyor mu | — (FLOW-03 denenmedi) |
| Kullanılan test hesapları | A (telefon), B (emülatör); SESS-02'de emülatöre A ile girildi |
| Genel sonuç | Koşullu geçti: engelleyici hata bulundu ve düzeltildi (aşağıda), kalan duman maddeleri denenmedi |

**Geçti:** ANDR-01 (Play build'de 403 düzeltmeden sonra yok), ANDR-02, REL-01, REL-04, REL-08 (düzeltildi), REL-07 (webhook'lar → `push` → FCM, `sent: 1`), REL-10 (analyze temiz, 554 test, `flutter build web --release` + deploy başarılı), AUTH-03 (yalnız AND: emülatörde 6 kutu, kodla giriş oldu), FLOW-01 (istek → kabul, iki yönde push), MSG-01, MSG-04 (rozet 2 → 0, DB'de okunmamış 0), NOT-02, LOB-01, LOB-03 (katıl → istek → kabul, push; lobi kapatıldı), MOD-02/03 (engelliyken mesaj geçmedi; engel kaldırıldı), MOD-04 (profil şikâyeti, `details` kaydedildi), MOD-05 (iki mesaj şikâyeti, `message_id` + `message_text` kaydedildi), SESS-02 (çıkışta eski oyuncunun push kaydı silindi, yeni hesap kendi verisini gördü).

**Denenmedi:** AUTH-03'ün web kısmı, AUTH-01/02/09, SIGNUP-04/06, PROF-02, FIND-01/08, FLOW-03, LINK-02, UI-01, WEB-01/02.

**Bölüm özeti:** kısmi duman testi olduğu için doldurulmadı; sayılar yukarıdaki listede.

**Bulunan hatalar**

| ID | Cihaz | Ne oldu | Önem | Hata no / PR |
|---|---|---|---|---|
| ANDR-01 / REL-07 / REL-08 | A | Play'den kurulan hiçbir telefonda push yoktu: Firebase Installations 403, FCM token yok, `push_tokens`'ta yalnız 3 eski satır. Firebase anahtarında ve assetlinks'te Play'in gerçek imza sertifikası yoktu. Anahtara SHA-1, assetlinks'e SHA-256 eklendi (yeni build gerekmedi); push uçtan uca doğrulandı. | Engelleyici (düzeltildi) | bugs.md 2026-12-15, PR #60 |
| — | A | Kabul edilen istek bildiriminde başlık "Maç Kabul Edildi" olur ama metin "…maç yapmak istiyor" kalır (tasarım gereği yalnız başlık/tip değişiyor). | Düşük | — |

**Test verisi (REL-13):** `reports`'ta 3 test şikâyeti (2026-12-15 21:29–21:33, `status = open`) ve iki hesap arasında test maçları/mesajları var; temizlenecek.

**Karar:** ☐ Yayınla  ☑ Kalan duman maddeleri denendikten sonra yayınla  ☐ Beklet
