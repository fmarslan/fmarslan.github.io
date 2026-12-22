---
layout: post
title: "Bir İş Görüşmesi, 182 Bayt ve Next.js: Geliştiricileri Hedefleyen Bir Saldırı"
date: 2026-12-22
description: "Sahte işe alım e-postasından Next.js yapılandırmasına ve SVG kılığındaki 182 baytlık JavaScript yükleyicisine uzanan gerçek olayın statik analizi."
lang: tr-TR
tags: [security, nextjs, supply-chain, social-engineering, malware]
translation_key: "fake-developer-interview-nextjs-2026-12-22"
permalink: /tr/2026/12/22/sahte-is-gorusmesi-nextjs.html
x_default_url: /tr/2026/12/22/sahte-is-gorusmesi-nextjs.html
published: true
image: /assets/img/recruitment-case/cover.png
image_alt: "Bir dosyanın içinden çıkan kırmızı geometrik parçayı gösteren soyut kapak"
---

22 Aralık 2026'da e-posta kutuma “Software Engineer &#8212; CEX Platform” konulu bir işe alım e-postası geldi. Merkezi bir kripto para borsası için yazılım geliştirici aranıyordu. Ekte dört sayfalık bir pozisyon açıklaması vardı. Benden beklenenlerden biri demo projeyi kurup çalıştırmaktı.

Bir geliştirici için oldukça tanıdık bir istek bu. Projenin nasıl çalıştığını anlamak, kodu incelemek ve teknik görüşmeye hazırlanmak günlük işimizin parçası. Tam da bu nedenle bu vaka üzerinde durmak istedim.

Statik incelemede karşıma çıkan en önemli dosya, yalnızca 182 bayt uzunluğunda bir sözde SVG idi.

## İş ilanından demo projeye

Gönderen adresi `info@yugabound[.]com` idi. [Yuga Labs'in resmî sitesinin](https://yuga.com/about/){:target="_blank" rel="noopener noreferrer"} alan adı `yuga.com`. İlanın veya gönderenin bu şirketle ilişkisini doğrulayamadım. Gerçek bir şirketin kimliği taklit edilmiş olabilir.

[19 Aralık 2026 tarihli üçüncü taraf alan adı raporu](https://www.uidomains.com/daily-report/bound/2026-12-19){:target="_blank" rel="noopener noreferrer"}, gönderenin alan adını o günün kayıtları arasında gösteriyor. Resmî RDAP verisiyle kayıt tarihini doğrulamadığım için bunu destekleyici bir işaret olarak değerlendiriyorum.

Beni şaşırtan noktalardan biri de e-postanın gelen kutuma kadar ulaşması. Kendi şirketimizden gönderdiğimiz meşru e-postaların spam filtrelerine takılmaması için epey uğraşıyoruz. Burada ise üçüncü taraf raporuna göre yalnızca üç gün önce kayıt listesine girmiş bir alan adı var. E-posta filtrelerinin neden bu mesajı kabul ettiğini belirleyebilmek için ileti başlıklarını ve teslimat verilerini ayrıca incelemek gerekir.

“Blockchain / Exchange Engineer — CEX Platform” başlıklı PDF 71.849 bayttı. pypdf, PyMuPDF ve pdfinfo ile statik olarak incelendiğinde JavaScript, gömülü dosya veya otomatik çalıştırma mekanizması saptanmadı. Son sayfa, Google Drive'dan bir demo projeyi kurup çalıştırmayı ve ardından bir Google Forms formu doldurmayı istiyordu.

Form anonim erişimde HTTP 401 döndürdü. Giriş yapmadım ve form göndermedim.

Drive'daki herkese açık klasörden alınan `ExTrade.zip`, bulut sandbox'ında ham arşiv olarak Python'un `zipfile` modülüyle incelendi. 416.730 baytlık ZIP'te 171 girdi ve bunların arasında 118 dosya vardı. Projeyi açıp çalıştırmadım, bağımlılık yüklemedim.

İşe alım akışı güveni adım adım kuruyor. Bir e-posta, profesyonel bir PDF, çevrimiçi başvuru formu ve bir teknik görev. Bir geliştiriciye kaynak kodu paylaşılmış bir demo vermek de son derece olağan. Arşivde gerçekten uygulama kaynakları vardı. Ancak herkese açık bir bağlantıdan indirilebilir olması, kaynağının güvenilir veya açık kaynak lisanslı olduğunu doğrulamıyor. Formun içeriği de anonim erişim mümkün olmadığından doğrulanamadı.

## 182 baytlık dosya

Arşivin kökünde alışıldık bir `next.config.js` bulunuyordu. Dosyanın 28. satırı bir SVG dosyasını `require` ediyordu.

![Next.js yapılandırmasındaki require satırı ve redakte edilmiş yükleyici kanıtı](/assets/img/recruitment-case/evidence-tr.png)

*Gerçek statik kanıtın redakte edilmiş yeniden sunumu. Kaynak dosyaların tamamı ve Base64 değerinin içeriği çıkarılmıştır.*

`src/assets/watermark.svg` uzantısına rağmen SVG biçiminde değildi. JavaScript kodu içeriyordu. Asenkron bir fonksiyon, Base64 ile gizlenmiş uzak bir adresi çözerek `axios.get` üzerinden HTTP GET isteği yapıyor ve dönen yanıtı `eval(res.data)` ile değerlendiriyordu.

Base64 burada şifreleme sağlamıyor. Adresin ilk bakışta görünmesini zorlaştırıyor. `eval` ise sunucudan dönen veriyi JavaScript olarak yorumlayabilen bir çağrı. Sunucu geçerli JavaScript döndürürse, kod o sürecin yetkileriyle çalışabilir. Bu iki davranışın bir araya gelmesi, uzak kod çalıştırmaya imkân veren bir yükleyici oluşturuyor.

## Bir geliştirme sunucusu nasıl saldırı yüzeyi olur?

Kök dizindeki `package.json` dosyasında `dev` ve `build` betikleri sırasıyla `next dev` ve `next build` çalıştırıyordu. [Next.js belgelerine göre](https://nextjs.org/docs/app/api-reference/config/next-config-js){:target="_blank" rel="noopener noreferrer"} yapılandırma dosyası sunucu ve derleme aşamalarında kullanılan bir Node.js modülüdür. Next.js, yapılandırma dosyasını yüklediğinde dosyanın içindeki `require` çağrısının tetiklenmesi mümkün. Dolayısıyla bir geliştiricinin normal geliştirme akışı içinde, henüz tarayıcıda uygulamayı görmeden, bu yükleyici devreye girebilir.

![İşe alım e-postasından olası uzak kod çalıştırmaya giden teknik akış](/assets/img/recruitment-case/flow-tr.png)

*Gerçek statik kanıta dayalı redakte edilmiş şema. Kesik çizgi, çalıştırılması halinde gerçekleşebilecek ve dinamik olarak doğrulanmamış aşamaları gösteriyor.*

Uzak sunucuya bağlanmadım, ikinci aşama yükünü almadım ve Next.js'i başlatmadım. Bu zincirin olası çalışma biçimini kaynak kodundan çıkarıyorum. İkinci aşamanın bu vakada hangi işlemleri yapacağına ilişkin dinamik kanıtım yok.

Bir geliştirme makinesinde kaynak kodlar, SSH anahtarları, paket kayıt defteri kimlik bilgileri, tarayıcı oturumları ve bulut erişim anahtarları aynı kullanıcı hesabından erişilebilir olabiliyor. Böyle bir yükleyicinin etkisi, çalıştığı sürecin erişebildiği kaynaklara bağlı.

Node.js ekosisteminin bu tür saldırılar açısından özellikle elverişli olduğunu düşünüyorum. Bir projede doğrudan eklediğimiz paketler, kendi bağımlılıklarıyla birlikte yüzlerce pakete dönüşebiliyor. JavaScript kodu geliştirme, paket kurulumu ve derleme süreçlerinde çalışabiliyor. Bu kadar geniş bir bağımlılık ve çalıştırma zincirini tek tek incelemek zor. Şüpheli bir çağrı bir paket, import veya yapılandırma dosyası içinde kolayca gözden kaçabilir. IDE'de Debug düğmesine basmak da geliştirme sunucusunu başlatıyorsa aynı tetikleme yoluna girebilir.

Derlenmiş dillerin de kendine özgü inceleme zorlukları var. Kaynak kodu bulunmayan bir ikili dosyada statik inceleme için disassembly veya decompilation gibi yöntemlerden, kodun gerçekten ne yaptığını anlayabilmek için de kontrollü davranış analizinden faydalanmak gerekebilir. Her iki durumda da önemli olan, tüm çalıştırma zincirini ve programın erişebildiği kaynakları anlamak.

## AI incelemeyi nasıl hızlandırdı?

Geçmişte bu tür davranışları aramak için gizlenmiş Base64 dizilerini, gömülü kodu ve alışılmadık dosyaları tek tek incelemek gerekebiliyordu. Bu kez AI destekli statik inceleme hızla SVG uzantısının arkasındaki JavaScript'e ve uzaktan kod değerlendiren çağrıya dikkatimi çekti. Ardından dosya yolu, boyut, yapılandırmadaki satır ve hash değerleri üzerinden bulguları doğruladım.

Burada AI'ın bana sağladığı şey, geniş bir kaynak ağacı içinde nereden bakmaya başlamam gerektiğini hızla göstermekti. Günümüzde AI, bağımlılık ve kaynak kod incelemesini, şüpheli dosyaların ayıklanmasını ve izole ortamda elde edilen davranış kayıtlarının yorumlanmasını ciddi ölçüde hızlandırabiliyor. Bulguların doğrulanması ve kodun hangi yetkilerle çalışacağına karar verilmesi ise hâlâ mühendislik işi.

Bu nedenle güvenmediğim bir projeyi değerlendirirken en sağlıklı yaklaşımın yalıtılmış bir sandbox'ta önce statik analiz yapmak, gerekiyorsa kontrollü koşullarda davranışını incelemek olduğunu düşünüyorum. Bu vakada statik kanıtlar yeterliydi.

## Daha önce aynı yöntem kullanılmış mı?

Microsoft'un Mart 2026 tarihli [Contagious Interview araştırması](https://www.microsoft.com/en-us/security/blog/2026/03/11/contagious-interview-malware-delivered-through-fake-developer-job-interviews/){:target="_blank" rel="noopener noreferrer"}, yazılım geliştiricilere yönelik sahte işe alım süreçlerinde teknik görevler üzerinden zararlı kod çalıştırılmaya çalışıldığını belgeliyor.

Daha somut bir benzerlik 30 Ekim 2026'da Guillain Bisimwa'nın yayımladığı [kendi olay analizi](https://guillainbisimwa.medium.com/i-applied-for-a-job-they-opened-a-shell-on-my-mac-2e60e668fa44){:target="_blank" rel="noopener noreferrer"}. Onun örneğinde de aynı dosya yolu, 182 baytlık boyut ve uzak IP ile yol bilgisi görülüyor. Yayımlanan yükleyici özetinin başlangıç ve bitiş karakterleri de benim hesapladığım SHA-256 ile eşleşiyor. O olayda uzaktan erişim aracı (RAT) ve tarayıcı kimlik bilgilerinin çalınması raporlanmış. Benim incelememde bu faaliyetler gözlemlenmedi.

İlgili endpoint hakkında ayrıca [AbuseIPDB üzerinde bir kullanıcı bildirimi](https://www.abuseipdb.com/check/162.0.228.62){:target="_blank" rel="noopener noreferrer"} bulunuyor. Bu tür üçüncü taraf raporları soruşturmayı destekler ancak tek başına aktörün kimliğini kanıtlamaz.

Bulgular, Contagious Interview benzeri bir kampanyayla güçlü teknik benzerlik gösteriyor. Eldeki kanıtla kesin bir saldırgan veya örgüt atfı yapamam.

## Önce çalıştırma zincirini inceleyin

Bir projeyi değerlendirirken çoğu zaman iş mantığına odaklanıyoruz. Böyle bir görevde ilk incelemem gereken yer, kodun nasıl çalışmaya başladığı.

- İşe alım talebini şirketin resmî kanallarından bağımsız olarak doğrulayın.
- Güvenilirliği belirsiz projeyi kişisel veya kurumsal geliştirme makinenizde IDE ile açmayın ve çalıştırmayın. Güvenli bir ortamda önce arşivi ve metin olarak kaynak dosyaları statik inceleyin.
- `package.json`, kilit dosyaları, bağımlılıklar, lifecycle betikleri, build yapılandırmaları ve beklenmedik import'ları kontrol edin. Görsel olarak adlandırılmış dosyaların gerçek içeriğine de bakın.
- Dinamik inceleme gerekiyorsa boş, izole bir sanal makine kullanın. Üretim anahtarları, kişisel hesaplar, kimlik bilgileri veya paylaşımlı çalışma klasörleri bulunmasın. Ağ erişimini gereksinime göre sınırlandırın.

Şüpheli proje çalıştırıldıysa cihazı ağdan izole edin, güvenlik ekibini bilgilendirin ve olay müdahalesini başlatın. Temiz bir cihazdan oturumları, SSH anahtarlarını ve API tokenlarını iptal edip yenileyin. Bulguları koruyun ve etkilenen hesapları inceleyin.

## Teknik göstergeler (IOC)

İlişkilendirme ve savunma amaçlı göstergeler aşağıda. Adresler yanlışlıkla bağlantı kurulmasını önlemek için defang edilmiştir.

| Gösterge | Değer |
|---|---|
| Gönderen alan adı | `yugabound[.]com` |
| Uzak IP ve port | `162[.]0[.]228[.]62:3000` |
| Uzak yol | `/task/parser5` |
| Proje arşivi | `ExTrade.zip` |
| Yapılandırma dosyası | `next.config.js` |
| Yükleyici dosyası | `src/assets/watermark.svg` |

Aşağıdaki tabloda dosyaların SHA-256 özetleri yer alıyor.

| Dosya | SHA-256 |
|---|---|
| PDF | <code style="overflow-wrap:anywhere;word-break:break-all">f8fae4ba97ecd3ea90de213ff40ae4a88234d4e91bf5d8c42191f3e6555b4438</code> |
| ExTrade.zip | <code style="overflow-wrap:anywhere;word-break:break-all">26fc67e140e9f3deeb556bc5f8297043b39cfd6e67b723a18da209163f9a590d</code> |
| src/assets/watermark.svg | <code style="overflow-wrap:anywhere;word-break:break-all">a79dee440e8660d9117a447abba9e0bfa84e6be7ae31fd850dc5912c2afe5b2c</code> |
| next.config.js | <code style="overflow-wrap:anywhere;word-break:break-all">9363dcbac878cda3cf6fabfbae6ce9bcdda549c8a002341cf05ab9b01c255570</code> |

İnceleme statik analizle sınırlıydı. Kullanılabilir bir antivirüs motoru yoktu ve VirusTotal özet sorgusu sonuç vermedi. Bu durum dosyaların güvenli olduğuna dair bir bulgu sağlamıyor. Kanıtların orijinalleri, özel bağlantılar ve adresi gizleyen Base64 değerleri yayımlanmıyor.

## Son söz

Bir geliştirici olarak bir projeye hızlıca bakabilmek kıymetli bir beceri. Ancak bize gönderilen kodun çalışmasına izin vermek bir güven kararı. Dosyanın adı, uzantısı veya iş ilanının ne kadar profesyonel göründüğü bu kararın yerini tutamaz.

Bu vakada 182 bayt, projenin kalanından daha önemliydi.
