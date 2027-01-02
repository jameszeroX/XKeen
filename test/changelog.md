### Changelog

#### XKeen 2.3 Beta (время сборки: 2027-01-02 13:28:59 MSK)

Сборка из [`540a972`](https://github.com/jameszeroX/XKeen/commit/540a97260b759456c214a68ad64893cbde7c72a3).

Скачать: [xkeen.tar.gz](https://github.com/jameszeroX/XKeen/raw/18762109e8c449e5e37b09050fe8408d329665f8/test/xkeen.tar.gz)

Изменения с прошлой сборки: [`e3993b7...540a972`](https://github.com/jameszeroX/XKeen/compare/e3993b7c996242daaa0a99616cefebbefb17523e...540a97260b759456c214a68ad64893cbde7c72a3).

###### Коммиты

- fix(netfilter): deduplicate routes by (prefix, metric) in configure_route ([`540a972`](https://github.com/jameszeroX/XKeen/commit/540a97260b759456c214a68ad64893cbde7c72a3)) — rangerxxyy

---

#### XKeen 2.3 Beta (время сборки: 2027-01-02 13:05:36 MSK)

Сборка из [`c86f408`](https://github.com/jameszeroX/XKeen/commit/c86f408a30e6be1b80cc974a2bf6368f41dd19be).

Скачать: [xkeen.tar.gz](https://github.com/jameszeroX/XKeen/raw/e3993b7c996242daaa0a99616cefebbefb17523e/test/xkeen.tar.gz)

Изменения с прошлой сборки: [`6b36c7f...c86f408`](https://github.com/jameszeroX/XKeen/compare/6b36c7f6709cff344ce3b53667d167b7bf5c24f3...c86f408a30e6be1b80cc974a2bf6368f41dd19be).

###### Коммиты

- fix(netfilter): do not wait for IPv6 default route in policy table during configure_route 6 ([`c86f408`](https://github.com/jameszeroX/XKeen/commit/c86f408a30e6be1b80cc974a2bf6368f41dd19be)) — rangerxxyy

---

#### XKeen 2.3 Beta (время сборки: 2027-01-02 12:30:40 MSK)

Сборка из [`aef5110`](https://github.com/jameszeroX/XKeen/commit/aef5110fffc2883a8176b12b3cdb11330a69d1c5).

Скачать: [xkeen.tar.gz](https://github.com/jameszeroX/XKeen/raw/6b36c7f6709cff344ce3b53667d167b7bf5c24f3/test/xkeen.tar.gz)

Изменения с прошлой сборки: [`a1784b0...aef5110`](https://github.com/jameszeroX/XKeen/compare/a1784b0ca8d5f2e156455e1a4218654b1b5d0c05...aef5110fffc2883a8176b12b3cdb11330a69d1c5).

###### Коммиты

- fix(netfilter): avoid false hook failures on deny-mac sync, geo refill destroy, flagged empty set and control routes ([`aef5110`](https://github.com/jameszeroX/XKeen/commit/aef5110fffc2883a8176b12b3cdb11330a69d1c5)) — rangerxxyy

---

#### XKeen 2.3 Beta (время сборки: 2027-01-02 12:02:15 MSK)

Сборка из [`5ac5f19`](https://github.com/jameszeroX/XKeen/commit/5ac5f19fc64c03b2150ff591c790f645f1516a98).

Скачать: [xkeen.tar.gz](https://github.com/jameszeroX/XKeen/raw/a1784b0ca8d5f2e156455e1a4218654b1b5d0c05/test/xkeen.tar.gz)

Изменения с прошлой сборки: [`68f7702...5ac5f19`](https://github.com/jameszeroX/XKeen/compare/68f7702a926f4c95a951e67a5a1ab20b21255fb8...5ac5f19fc64c03b2150ff591c790f645f1516a98).

###### Коммиты

- Avoid early exit when verifying ipset contents ([`5ac5f19`](https://github.com/jameszeroX/XKeen/commit/5ac5f19fc64c03b2150ff591c790f645f1516a98)) — jameszeroX

---

#### XKeen 2.3 Beta (время сборки: 2027-01-01 16:30:38 MSK)

Сборка из [`9ee13ca`](https://github.com/jameszeroX/XKeen/commit/9ee13caa984bdaf747fb06568aaa3b1fcf5c70e1).

Скачать: [xkeen.tar.gz](https://github.com/jameszeroX/XKeen/raw/68f7702a926f4c95a951e67a5a1ab20b21255fb8/test/xkeen.tar.gz)

Изменения с прошлой сборки: [`50aedd9...9ee13ca`](https://github.com/jameszeroX/XKeen/compare/50aedd975ce4cc5db75bb77621442b5290b27708...9ee13caa984bdaf747fb06568aaa3b1fcf5c70e1).

###### Коммиты

- fix(init): serialize coldstart guard reclaim and release through _lock_reap ([`9ee13ca`](https://github.com/jameszeroX/XKeen/commit/9ee13caa984bdaf747fb06568aaa3b1fcf5c70e1)) — Dmitry Avdonkin

---

#### XKeen 2.3 Beta (время сборки: 2027-01-01 15:41:59 MSK)

Сборка из [`bddef9f`](https://github.com/jameszeroX/XKeen/commit/bddef9fb762debd3faab22a88c8f2482e7c8ceee).

Скачать: [xkeen.tar.gz](https://github.com/jameszeroX/XKeen/raw/50aedd975ce4cc5db75bb77621442b5290b27708/test/xkeen.tar.gz)

Изменения с прошлой сборки: [`37a9ba0...bddef9f`](https://github.com/jameszeroX/XKeen/compare/37a9ba0091a3b4c58424361c08b2c9e978d76384...bddef9fb762debd3faab22a88c8f2482e7c8ceee).

###### Коммиты

- fix(init): harden lock reclaim race, RCI poll budget and emergency_clear retries ([`6d065d2`](https://github.com/jameszeroX/XKeen/commit/6d065d200d3e54903daafa80e1cb6bd8461f42a7)) — rangerxxyy
- fix(init): place lock helpers cleanly to avoid cross-PR conflicts ([`4f8ecff`](https://github.com/jameszeroX/XKeen/commit/4f8ecff5f87c29a7a7e3dd2df62167ac03d6663c)) — rangerxxyy
- fix(init): address PR 358 audit blockers (api_cache JSON retries, empty/orphan lock reap, watchdog rc) ([`2c02e9a`](https://github.com/jameszeroX/XKeen/commit/2c02e9aa8c6b1df49bb587aacdf2d655301a6901)) — rangerxxyy
- fix(init): serialize lock recovery and extend watchdog cleanup wait ([`bddef9f`](https://github.com/jameszeroX/XKeen/commit/bddef9fb762debd3faab22a88c8f2482e7c8ceee)) — レンジャー

---

#### XKeen 2.3 Beta (время сборки: 2027-01-01 15:32:55 MSK)

Сборка из [`ef79425`](https://github.com/jameszeroX/XKeen/commit/ef7942520f237994fe0e1d75505a1db2f4ae2615).

Скачать: [xkeen.tar.gz](https://github.com/jameszeroX/XKeen/raw/37a9ba0091a3b4c58424361c08b2c9e978d76384/test/xkeen.tar.gz)

Изменения с прошлой сборки: [`1d5a2ed...ef79425`](https://github.com/jameszeroX/XKeen/compare/1d5a2ed27e2de5e9f9b793c524bc4b5e7d66d326...ef7942520f237994fe0e1d75505a1db2f4ae2615).

###### Коммиты

- fix(downloaders): pass known expected_size as minimum to fetch_with_mirrors ([`ef79425`](https://github.com/jameszeroX/XKeen/commit/ef7942520f237994fe0e1d75505a1db2f4ae2615)) — rangerxxyy

---

#### XKeen 2.3 Beta (время сборки: 2027-01-01 15:17:24 MSK)

Сборка из [`d9d7395`](https://github.com/jameszeroX/XKeen/commit/d9d7395bd745e1f974b945e2eaa97070d52d2af8).

Скачать: [xkeen.tar.gz](https://github.com/jameszeroX/XKeen/raw/1d5a2ed27e2de5e9f9b793c524bc4b5e7d66d326/test/xkeen.tar.gz)

Изменения с прошлой сборки: [`55e1f4e...d9d7395`](https://github.com/jameszeroX/XKeen/compare/55e1f4edc093df87f313d6293b83071e47c609df...d9d7395bd745e1f974b945e2eaa97070d52d2af8).

###### Коммиты

- fix(install): validate xkeen and _xkeen/import.sh syntax and chmod before promotion ([`d9d7395`](https://github.com/jameszeroX/XKeen/commit/d9d7395bd745e1f974b945e2eaa97070d52d2af8)) — rangerxxyy

---

#### XKeen 2.3 Beta (время сборки: 2027-01-01 15:10:28 MSK)

Сборка из [`4add50f`](https://github.com/jameszeroX/XKeen/commit/4add50fd0649c7325a91804c5e5289ca788dcb15).

Скачать: [xkeen.tar.gz](https://github.com/jameszeroX/XKeen/raw/55e1f4edc093df87f313d6293b83071e47c609df/test/xkeen.tar.gz)

Изменения с прошлой сборки: [`6311f99...4add50f`](https://github.com/jameszeroX/XKeen/compare/6311f99834f051e48cd5d46742ee706baa1d32b8...4add50fd0649c7325a91804c5e5289ca788dcb15).

###### Коммиты

- fix(netfilter): copy multipath routes into the TProxy table as a whole ([`4add50f`](https://github.com/jameszeroX/XKeen/commit/4add50fd0649c7325a91804c5e5289ca788dcb15)) — Dmitry Avdonkin

---

#### XKeen 2.3 Beta (время сборки: 2027-01-01 15:07:59 MSK)

Сборка из [`69762f3`](https://github.com/jameszeroX/XKeen/commit/69762f30fa64c6aba79c305560b158c7ed107d49).

Скачать: [xkeen.tar.gz](https://github.com/jameszeroX/XKeen/raw/6311f99834f051e48cd5d46742ee706baa1d32b8/test/xkeen.tar.gz)

Изменения с прошлой сборки: [`fe39411...69762f3`](https://github.com/jameszeroX/XKeen/compare/fe39411a58fe3e6733fd8b93134276d36b0eda6f...69762f30fa64c6aba79c305560b158c7ed107d49).

###### Коммиты

- fix(ipv6): avoid jq Oniguruma test in prefix parsing ([`69762f3`](https://github.com/jameszeroX/XKeen/commit/69762f30fa64c6aba79c305560b158c7ed107d49)) — レンジャー

---

#### XKeen 2.3 Beta (время сборки: 2027-01-01 14:52:45 MSK)

Сборка из [`8f4c7cf`](https://github.com/jameszeroX/XKeen/commit/8f4c7cf7fb660a0359bf8ae48bcd07e7acec57c8).

Скачать: [xkeen.tar.gz](https://github.com/jameszeroX/XKeen/raw/fe39411a58fe3e6733fd8b93134276d36b0eda6f/test/xkeen.tar.gz)

Изменения с прошлой сборки: [`6ffd0cd...8f4c7cf`](https://github.com/jameszeroX/XKeen/compare/6ffd0cd360e0a9df0c86fa3defd66eb7f60a953a...8f4c7cf7fb660a0359bf8ae48bcd07e7acec57c8).

###### Коммиты

- fix(netfilter): propagate route rebuild, wan_exclude and geo refill errors ([`ac1d716`](https://github.com/jameszeroX/XKeen/commit/ac1d716a5d57b367ea95619d5cb5bbc0260bc187)) — rangerxxyy
- fix(netfilter): address PR 357 audit blockers (empty table, linkdown strip, deferred exit, empty geo) ([`fddfc5d`](https://github.com/jameszeroX/XKeen/commit/fddfc5d4e543d7850cd137176697e83cd586471c)) — rangerxxyy
- fix(netfilter): preserve fwmark rule on route failures and reset wan state on errors ([`8f4c7cf`](https://github.com/jameszeroX/XKeen/commit/8f4c7cf7fb660a0359bf8ae48bcd07e7acec57c8)) — rangerxxyy

---

#### XKeen 2.3 Beta (время сборки: 2027-01-01 13:34:30 MSK)

Сборка из [`1768c08`](https://github.com/jameszeroX/XKeen/commit/1768c082842c5db703c92aa12fc7c1d449afb460).

Скачать: [xkeen.tar.gz](https://github.com/jameszeroX/XKeen/raw/6ffd0cd360e0a9df0c86fa3defd66eb7f60a953a/test/xkeen.tar.gz)

Изменения с прошлой сборки: [`e04f397...1768c08`](https://github.com/jameszeroX/XKeen/compare/e04f3970b69870a8e08cd62e830c942173614b45...1768c082842c5db703c92aa12fc7c1d449afb460).

###### Коммиты

- fix(balancer): retry log lock released between mkdir and directory check ([`1768c08`](https://github.com/jameszeroX/XKeen/commit/1768c082842c5db703c92aa12fc7c1d449afb460)) — Dmitry Avdonkin

---

#### XKeen 2.3 Beta (время сборки: 2027-01-01 12:35:18 MSK)

Сборка из [`b6e9efd`](https://github.com/jameszeroX/XKeen/commit/b6e9efdde57d76bd2de1c179315603f6f87a7135).

Скачать: [xkeen.tar.gz](https://github.com/jameszeroX/XKeen/raw/e04f3970b69870a8e08cd62e830c942173614b45/test/xkeen.tar.gz)

Изменения с прошлой сборки: [`dc9ee58...b6e9efd`](https://github.com/jameszeroX/XKeen/compare/dc9ee58ce2090505c000cd8537908b241e534fbe...b6e9efdde57d76bd2de1c179315603f6f87a7135).

###### Коммиты

- feat(init): add optional core environment ([`b6e9efd`](https://github.com/jameszeroX/XKeen/commit/b6e9efdde57d76bd2de1c179315603f6f87a7135)) — レンジャー

---

#### XKeen 2.3 Beta (время сборки: 2027-01-01 11:58:18 MSK)

Сборка из [`417ccc3`](https://github.com/jameszeroX/XKeen/commit/417ccc3f98caa8f01cc2508d10fef2487c0035eb).

Скачать: [xkeen.tar.gz](https://github.com/jameszeroX/XKeen/raw/dc9ee58ce2090505c000cd8537908b241e534fbe/test/xkeen.tar.gz)

Изменения с прошлой сборки: [`8165136...417ccc3`](https://github.com/jameszeroX/XKeen/compare/81651362096b8e4cf86b692f2bf0feefc616373e...417ccc3f98caa8f01cc2508d10fef2487c0035eb).

###### Коммиты

- Keep new backups during rotation ([`417ccc3`](https://github.com/jameszeroX/XKeen/commit/417ccc3f98caa8f01cc2508d10fef2487c0035eb)) — jameszeroX

---

#### XKeen 2.3 Beta (время сборки: 2027-01-01 11:54:17 MSK)

Сборка из [`d174dea`](https://github.com/jameszeroX/XKeen/commit/d174deaab906343b3ee46a356ebdcb273aa23807).

Скачать: [xkeen.tar.gz](https://github.com/jameszeroX/XKeen/raw/81651362096b8e4cf86b692f2bf0feefc616373e/test/xkeen.tar.gz)

Изменения с прошлой сборки: [`2d6032e...d174dea`](https://github.com/jameszeroX/XKeen/compare/2d6032e94eb0886ce87873ffb62cb3da7ce9e4f7...d174deaab906343b3ee46a356ebdcb273aa23807).

###### Коммиты

- feat(backups): add optional xkeen.backups.max_count auto-rotation in xkeen.json ([`4aec497`](https://github.com/jameszeroX/XKeen/commit/4aec497141e01a2696b343792e9bf81453fbaad8)) — rangerxxyy
- fix(backups): tighten backup name filter, handle stat errors and mtime ties (A08) ([`a6a6b8d`](https://github.com/jameszeroX/XKeen/commit/a6a6b8d65c6dceb3d337526e1be9fec64939a912)) — rangerxxyy
- fix(backups): reject incomplete backup before rotation ([`d174dea`](https://github.com/jameszeroX/XKeen/commit/d174deaab906343b3ee46a356ebdcb273aa23807)) — rangerxxyy

---

#### XKeen 2.3 Beta (время сборки: 2027-01-01 11:50:33 MSK)

Сборка из [`bb70ecd`](https://github.com/jameszeroX/XKeen/commit/bb70ecd0b4e9c19c965e3276a003a5dcfe3c647f).

Скачать: [xkeen.tar.gz](https://github.com/jameszeroX/XKeen/raw/2d6032e94eb0886ce87873ffb62cb3da7ce9e4f7/test/xkeen.tar.gz)

Изменения с прошлой сборки: [`8050b51...bb70ecd`](https://github.com/jameszeroX/XKeen/compare/8050b51e55350ce4fe60167964d4501e9755d4c7...bb70ecd0b4e9c19c965e3276a003a5dcfe3c647f).

###### Коммиты

- feat(init): add optional xkeen.keep_geoipset boolean in xkeen.json ([`b573c65`](https://github.com/jameszeroX/XKeen/commit/b573c65d1af7c9cd90f8349c9ed614a8d85f1589)) — rangerxxyy
- fix(geoipset): handle empty or multi-document xkeen.json in keep_geoipset (A10) ([`110ffd5`](https://github.com/jameszeroX/XKeen/commit/110ffd50f2cba810e438341bf32d8210461fde18)) — rangerxxyy
- perf(init): skip jq when keep_geoipset is absent from cached settings ([`bb70ecd`](https://github.com/jameszeroX/XKeen/commit/bb70ecd0b4e9c19c965e3276a003a5dcfe3c647f)) — rangerxxyy

---

#### XKeen 2.3 Beta (время сборки: 2026-12-31 21:18:54 MSK)

Сборка из [`a7a8532`](https://github.com/jameszeroX/XKeen/commit/a7a8532f848078de600d986615a235560c6353b6).

Скачать: [xkeen.tar.gz](https://github.com/jameszeroX/XKeen/raw/8050b51e55350ce4fe60167964d4501e9755d4c7/test/xkeen.tar.gz)

Изменения с прошлой сборки: [`7863ce3...a7a8532`](https://github.com/jameszeroX/XKeen/compare/7863ce35441c8156c90833fc65c75552446c180e...a7a8532f848078de600d986615a235560c6353b6).

###### Коммиты

- fix(strict-killswitch): support AGH Fix marks, static routes and selective xt_PPE bypass ([`c3daed2`](https://github.com/jameszeroX/XKeen/commit/c3daed2849c4bc29bb277e48f4e71cb79eb716d8)) — rangerxxyy
- fix(strict-killswitch): skip xt_PPE rules when nf_conntrack_fastnat is 0 ([`a7a8532`](https://github.com/jameszeroX/XKeen/commit/a7a8532f848078de600d986615a235560c6353b6)) — rangerxxyy

---

#### XKeen 2.3 Beta (время сборки: 2026-12-31 21:16:25 MSK)

Сборка из [`6fb4ec2`](https://github.com/jameszeroX/XKeen/commit/6fb4ec2533fa6c739b6b814541e59730094defc4).

Скачать: [xkeen.tar.gz](https://github.com/jameszeroX/XKeen/raw/7863ce35441c8156c90833fc65c75552446c180e/test/xkeen.tar.gz)

Изменения с прошлой сборки: [`b83c1e9...6fb4ec2`](https://github.com/jameszeroX/XKeen/compare/b83c1e9c8d0803c642d52b16addd5d35e2d63c7e...6fb4ec2533fa6c739b6b814541e59730094defc4).

###### Коммиты

- feat(init): add optional xkeen.hooks (post_start, post_stop) in xkeen.json ([`434ad4c`](https://github.com/jameszeroX/XKeen/commit/434ad4c7150df48ba0f8624811f8b51675e06115)) — rangerxxyy
- feat(init): notify hooks of startup failures and emergency kill-switch activation ([`b48158f`](https://github.com/jameszeroX/XKeen/commit/b48158f8d6240670e9282ee084d3728003ff88d3)) — rangerxxyy
- fix(hooks): harden hook path permissions, parent ownership and symlink checks (A07) ([`28d7a18`](https://github.com/jameszeroX/XKeen/commit/28d7a187f95862cdabf4b38db6f89f4cbe809f67)) — rangerxxyy
- fix(hooks): place _run_user_hook cleanly to avoid cross-PR conflicts ([`4d03c74`](https://github.com/jameszeroX/XKeen/commit/4d03c74c438f34937c06d4142eac11a8cf17d67e)) — rangerxxyy
- fix(hooks): preserve XKEEN_MODE in post_stop, cover running-branch on_failure and update docs ([`6fb4ec2`](https://github.com/jameszeroX/XKeen/commit/6fb4ec2533fa6c739b6b814541e59730094defc4)) — rangerxxyy

---

#### XKeen 2.3 Beta (время сборки: 2026-12-31 21:14:55 MSK)

Сборка из [`1fb76e3`](https://github.com/jameszeroX/XKeen/commit/1fb76e307732c13f6908d7eaa567e7cf1723e987).

Скачать: [xkeen.tar.gz](https://github.com/jameszeroX/XKeen/raw/b83c1e9c8d0803c642d52b16addd5d35e2d63c7e/test/xkeen.tar.gz)

Изменения с прошлой сборки: [`dd7fd83...1fb76e3`](https://github.com/jameszeroX/XKeen/compare/dd7fd836bb6e0abe729bdba98c8d8d303a4e8348...1fb76e307732c13f6908d7eaa567e7cf1723e987).

###### Коммиты

- fix(netfilter): use family-aware ip rule lookup, guard empty geoipset swap and dedup aghfix marks ([`d63ae4c`](https://github.com/jameszeroX/XKeen/commit/d63ae4cd0249f98acaccb5c4133b7a32d4adf661)) — rangerxxyy
- fix(netfilter): harden geoipset swap and route lookup checks ([`56d43ff`](https://github.com/jameszeroX/XKeen/commit/56d43ff474e56f775c213ce3430f2d8a841544e6)) — rangerxxyy
- fix(geoipset): reject empty runtime replacements before swap ([`1fb76e3`](https://github.com/jameszeroX/XKeen/commit/1fb76e307732c13f6908d7eaa567e7cf1723e987)) — rangerxxyy

---

#### XKeen 2.3 Beta (время сборки: 2026-12-31 21:13:09 MSK)

Сборка из [`677bd10`](https://github.com/jameszeroX/XKeen/commit/677bd100fab6edcd679d1014cb9b18d530a7d8c2).

Скачать: [xkeen.tar.gz](https://github.com/jameszeroX/XKeen/raw/dd7fd836bb6e0abe729bdba98c8d8d303a4e8348/test/xkeen.tar.gz)

Изменения с прошлой сборки: [`1796861...677bd10`](https://github.com/jameszeroX/XKeen/compare/1796861758cbcb4da010f69bf9e05bcea4fc8dd7...677bd100fab6edcd679d1014cb9b18d530a7d8c2).

###### Коммиты

- fix(netfilter): preflight firewall dumps before applying rules ([`7a746bc`](https://github.com/jameszeroX/XKeen/commit/7a746bceaffaab419cd5be1355805d4f55cbbc6c)) — rangerxxyy
- fix(netfilter): isolate preflight helper placement to avoid cross-PR conflicts ([`13d16e3`](https://github.com/jameszeroX/XKeen/commit/13d16e39f1964acb4067ec8b8a0bbdbac65ecbfa)) — rangerxxyy
- fix(netfilter): retry unstable snapshots and isolate emergency cleanup ([`677bd10`](https://github.com/jameszeroX/XKeen/commit/677bd100fab6edcd679d1014cb9b18d530a7d8c2)) — rangerxxyy

---

#### XKeen 2.3 Beta (время сборки: 2026-12-31 12:56:25 MSK)

Сборка из [`4d0e4e6`](https://github.com/jameszeroX/XKeen/commit/4d0e4e601733bebcf7bc2c1b6c386fd45a6d08e2).

Скачать: [xkeen.tar.gz](https://github.com/jameszeroX/XKeen/raw/1796861758cbcb4da010f69bf9e05bcea4fc8dd7/test/xkeen.tar.gz)

Изменения с прошлой сборки: [`ce2e1b7...4d0e4e6`](https://github.com/jameszeroX/XKeen/compare/ce2e1b7ed05d1508a6ca79df3a56f37d39d49c0e...4d0e4e601733bebcf7bc2c1b6c386fd45a6d08e2).

###### Коммиты

- feat(netfilter): redirect fake-ip range to proxy via xkeen.json option ([`4d0e4e6`](https://github.com/jameszeroX/XKeen/commit/4d0e4e601733bebcf7bc2c1b6c386fd45a6d08e2)) — zxc-rv

---

#### XKeen 2.3 Beta (время сборки: 2026-12-31 10:09:59 MSK)

Сборка из [`e370761`](https://github.com/jameszeroX/XKeen/commit/e37076134d37c2594d8a8b787f8401754b94f9d4).

Скачать: [xkeen.tar.gz](https://github.com/jameszeroX/XKeen/raw/ce2e1b7ed05d1508a6ca79df3a56f37d39d49c0e/test/xkeen.tar.gz)

Изменения с прошлой сборки: [`a545499...e370761`](https://github.com/jameszeroX/XKeen/compare/a545499e5a1c86aacfbfe48696d3b9d211383a8a...e37076134d37c2594d8a8b787f8401754b94f9d4).

###### Коммиты

- fix: прежнее ядро возвращается, если обновлённое не запустилось ([`043a5b7`](https://github.com/jameszeroX/XKeen/commit/043a5b7ac181477c7929878758933ec27d416652)) — Dmitry Avdonkin
- fix: очистка не удаляет прежнее ядро во время обновления ([`e370761`](https://github.com/jameszeroX/XKeen/commit/e37076134d37c2594d8a8b787f8401754b94f9d4)) — Dmitry Avdonkin

---

#### XKeen 2.3 Beta (время сборки: 2026-12-30 13:42:35 MSK)

Сборка из [`b272cfa`](https://github.com/jameszeroX/XKeen/commit/b272cfa83b1cf6e719c8faa1c38aeb223b93c362).

Скачать: [xkeen.tar.gz](https://github.com/jameszeroX/XKeen/raw/a545499e5a1c86aacfbfe48696d3b9d211383a8a/test/xkeen.tar.gz)

Изменения с прошлой сборки: [`ab1c64c...b272cfa`](https://github.com/jameszeroX/XKeen/compare/ab1c64c984c199c2e6b761274998f093339af3be...b272cfa83b1cf6e719c8faa1c38aeb223b93c362).

###### Коммиты

- feat(netfilter): add opt-in IPv4 client guard during NDM rebuilds ([`7eae31e`](https://github.com/jameszeroX/XKeen/commit/7eae31ec8355461aacafdf2d88ce4edf57085a90)) — rangerxxyy
- feat(netfilter): preserve direct, ipset, dscp 61/62 and LAN routes under strict killswitch ([`3f2027a`](https://github.com/jameszeroX/XKeen/commit/3f2027a62a784fcc0f9fff487cf3bfb46a806006)) — rangerxxyy
- fix(netfilter): scope Direct rules by policy mark, handle user_policies include ports and non-WAN LAN subnets ([`f968e2f`](https://github.com/jameszeroX/XKeen/commit/f968e2fe3ea712b3deef1fe895f47c2e21451b6f)) — rangerxxyy
- fix(netfilter): isolate per-policy Direct tokens, add connmark fallback, exclude all WAN devs ([`34f7683`](https://github.com/jameszeroX/XKeen/commit/34f768384f034b588f662ef986fa933e41f0e449)) — rangerxxyy
- fix(netfilter): run _renew_sync after resolve_user_policies and include routes in cache key ([`b05825d`](https://github.com/jameszeroX/XKeen/commit/b05825df97fca28c9036a08632252959f9e84321)) — rangerxxyy
- perf(netfilter): reuse static cache checks and skip absent strict_killswitch ([`b92d43d`](https://github.com/jameszeroX/XKeen/commit/b92d43d79229825f92b04dcd6ddc5ec66c8385f4)) — rangerxxyy
- fix(netfilter): isolate renew-guard placement for clean cross-PR merges ([`b272cfa`](https://github.com/jameszeroX/XKeen/commit/b272cfa83b1cf6e719c8faa1c38aeb223b93c362)) — rangerxxyy

---

#### XKeen 2.3 Beta (время сборки: 2026-12-30 12:58:12 MSK)

Сборка из [`46995b9`](https://github.com/jameszeroX/XKeen/commit/46995b9ef513dad103dbe27e469be688598d05af).

Скачать: [xkeen.tar.gz](https://github.com/jameszeroX/XKeen/raw/ab1c64c984c199c2e6b761274998f093339af3be/test/xkeen.tar.gz)

Изменения с прошлой сборки: [`364cc77...46995b9`](https://github.com/jameszeroX/XKeen/compare/364cc77e9911c28d9c0f57d752e929cbde0e103d...46995b9ef513dad103dbe27e469be688598d05af).

###### Коммиты

- fix(logging): do not fall back to syslog on file write errors ([`46995b9`](https://github.com/jameszeroX/XKeen/commit/46995b9ef513dad103dbe27e469be688598d05af)) — rangerxxyy

---

#### XKeen 2.3 Beta (время сборки: 2026-12-29 21:18:49 MSK)

Сборка из [`c125f90`](https://github.com/jameszeroX/XKeen/commit/c125f9094f271e50d786ecc037c8eca6889cbb0d).

Скачать: [xkeen.tar.gz](https://github.com/jameszeroX/XKeen/raw/364cc77e9911c28d9c0f57d752e929cbde0e103d/test/xkeen.tar.gz)

Изменения с прошлой сборки: [`a227610...c125f90`](https://github.com/jameszeroX/XKeen/compare/a2276102c7632f8f6f60a34d86edff657b6e0002...c125f9094f271e50d786ecc037c8eca6889cbb0d).

###### Коммиты

- Fix ANSI color handling in shell scripts ([`c125f90`](https://github.com/jameszeroX/XKeen/commit/c125f9094f271e50d786ecc037c8eca6889cbb0d)) — jameszeroX

---

#### XKeen 2.3 Beta (время сборки: 2026-12-29 20:43:05 MSK)

Сборка из [`32557c6`](https://github.com/jameszeroX/XKeen/commit/32557c6a6f680c3a99757d863e570d8833fa061a).

Скачать: [xkeen.tar.gz](https://github.com/jameszeroX/XKeen/raw/a2276102c7632f8f6f60a34d86edff657b6e0002/test/xkeen.tar.gz)

Изменения с прошлой сборки: [`1b5fdf0...32557c6`](https://github.com/jameszeroX/XKeen/compare/1b5fdf0a2bf9833f9ec31eee8172c9fa593d748b...32557c6a6f680c3a99757d863e570d8833fa061a).

###### Коммиты

- fix(netfilter): harden clean_firewall, killswitch unlink and geo_tmp cleanup ([`32557c6`](https://github.com/jameszeroX/XKeen/commit/32557c6a6f680c3a99757d863e570d8833fa061a)) — rangerxxyy

---

#### XKeen 2.3 Beta (время сборки: 2026-12-29 20:06:20 MSK)

Сборка из [`d3a03de`](https://github.com/jameszeroX/XKeen/commit/d3a03deec0bcb8cedcaf162e591f9a9ae6ab7273).

Скачать: [xkeen.tar.gz](https://github.com/jameszeroX/XKeen/raw/1b5fdf0a2bf9833f9ec31eee8172c9fa593d748b/test/xkeen.tar.gz)

Изменения с прошлой сборки: [`06507a0...d3a03de`](https://github.com/jameszeroX/XKeen/compare/06507a0bdc071b765c9911d170aca7818052576d...d3a03deec0bcb8cedcaf162e591f9a9ae6ab7273).

###### Коммиты

- revert(killswitch): restore sleep 3, start_attempts=10 and its -uk migration ([`d3a03de`](https://github.com/jameszeroX/XKeen/commit/d3a03deec0bcb8cedcaf162e591f9a9ae6ab7273)) — rangerxxyy

---

#### XKeen 2.3 Beta (время сборки: 2026-12-29 17:50:18 MSK)

Сборка из [`84782cf`](https://github.com/jameszeroX/XKeen/commit/84782cfc8dc0d0dc2a5811accc05698e3d120a2f).

Скачать: [xkeen.tar.gz](https://github.com/jameszeroX/XKeen/raw/06507a0bdc071b765c9911d170aca7818052576d/test/xkeen.tar.gz)

Изменения с прошлой сборки: [`696e106...84782cf`](https://github.com/jameszeroX/XKeen/compare/696e106882cc3d11108967eb5ef778413fdadec7...84782cfc8dc0d0dc2a5811accc05698e3d120a2f).

###### Коммиты

- perf(killswitch): actively probe listening proxy ports on hold-restart instead of blind sleep 3 ([`ac1263f`](https://github.com/jameszeroX/XKeen/commit/ac1263f873e727e3a5cd49822120bff4aad3494e)) — rangerxxyy
- fix(init): reduce start_attempts from 10 to 2 and render ANSI colors in killswitch hold message ([`ce826af`](https://github.com/jameszeroX/XKeen/commit/ce826af5a6be935714a91feeb1e3c57df4cfa5a0)) — rangerxxyy
- fix(register): stop migrating legacy start_attempts=10 on -uk ([`84782cf`](https://github.com/jameszeroX/XKeen/commit/84782cfc8dc0d0dc2a5811accc05698e3d120a2f)) — rangerxxyy

---

#### XKeen 2.3 Beta (время сборки: 2026-12-29 13:01:39 MSK)

Сборка из [`acbf335`](https://github.com/jameszeroX/XKeen/commit/acbf335769f91e9a40e0da34fa7cfff079041b38).

Скачать: [xkeen.tar.gz](https://github.com/jameszeroX/XKeen/raw/696e106882cc3d11108967eb5ef778413fdadec7/test/xkeen.tar.gz)

Изменения с прошлой сборки: [`343f0c5...acbf335`](https://github.com/jameszeroX/XKeen/compare/343f0c51da0b9523a1f15c732089176c6f4e19c2...acbf335769f91e9a40e0da34fa7cfff079041b38).

###### Коммиты

- perf(init): parallelize RCI/firewall startup and skip redundant checks ([`13a870f`](https://github.com/jameszeroX/XKeen/commit/13a870fec95e26f0d8a3a03cbb2f02689fe5fb53)) — rangerxxyy
- perf(init): merge Mihomo mark jq checks, fast-skip absent listeners, keep passive geo_exclude across stop with flush detection ([`0cd207f`](https://github.com/jameszeroX/XKeen/commit/0cd207f3693b0dbab414685e7550aaf9389919d3)) — rangerxxyy
- fix(perf): harden ks.hold, deny_mac wait, ipset error check, YAML/JSON parsing while keeping ~506ms startup ([`5ddfbd0`](https://github.com/jameszeroX/XKeen/commit/5ddfbd03cdae1d6d4b75a5c54307a8c8d50100b3)) — rangerxxyy
- fix(geoipset): remove non-empty bypass in _load_geo_cached so partial deletions trigger reload ([`1819b97`](https://github.com/jameszeroX/XKeen/commit/1819b9774c47786f5e1f497f3544058e5160368b)) — rangerxxyy
- fix(init): wait on explicit RCI PIDs, flush emptied user ipsets, reap _deny_pid on all exits ([`acbf335`](https://github.com/jameszeroX/XKeen/commit/acbf335769f91e9a40e0da34fa7cfff079041b38)) — rangerxxyy

---

#### XKeen 2.3 Beta (время сборки: 2026-12-29 11:54:02 MSK)

Сборка из [`2113ad5`](https://github.com/jameszeroX/XKeen/commit/2113ad586603cbb6752f2cf16d429805057480fc).

Скачать: [xkeen.tar.gz](https://github.com/jameszeroX/XKeen/raw/343f0c51da0b9523a1f15c732089176c6f4e19c2/test/xkeen.tar.gz)

Изменения с прошлой сборки: [`a302de3...2113ad5`](https://github.com/jameszeroX/XKeen/compare/a302de330bd71cc8f0a612d3661684ce03585117...2113ad586603cbb6752f2cf16d429805057480fc).

###### Коммиты

- fix(killswitch): verify numeric jump listings and require persisted hold ([`6a3f1af`](https://github.com/jameszeroX/XKeen/commit/6a3f1afd8412373b48f3c3f95fdf5b30c250c3d5)) — rangerxxyy
- fix(killswitch): delimit chain variable in jump check (SC1087) ([`c7264e0`](https://github.com/jameszeroX/XKeen/commit/c7264e0b4ff394d8e037e22ca813c041d7e93542)) — rangerxxyy
- fix(killswitch): write ks.hold atomically via temp file ([`e557b14`](https://github.com/jameszeroX/XKeen/commit/e557b14cf370d20bc34be395d4a0c728d3ae7439)) — rangerxxyy
- fix(killswitch): keep installing DROP on PREROUTING read error, fail on mangle read error in disable, preserve DROP in emergency_clear ([`2113ad5`](https://github.com/jameszeroX/XKeen/commit/2113ad586603cbb6752f2cf16d429805057480fc)) — rangerxxyy

---

#### XKeen 2.3 Beta (время сборки: 2026-12-29 11:52:14 MSK)

Сборка из [`a15d188`](https://github.com/jameszeroX/XKeen/commit/a15d188efc29039821fb866167c49f3089e7871a).

Скачать: [xkeen.tar.gz](https://github.com/jameszeroX/XKeen/raw/a302de330bd71cc8f0a612d3661684ce03585117/test/xkeen.tar.gz)

Изменения с прошлой сборки: [`05210bf...a15d188`](https://github.com/jameszeroX/XKeen/compare/05210bf31e934b9f8b49bb13e02fa7e479e7e5a1...a15d188efc29039821fb866167c49f3089e7871a).

###### Коммиты

- fix(logging): tighten existing root log dir to 0700 and fallback to syslog on write error ([`a15d188`](https://github.com/jameszeroX/XKeen/commit/a15d188efc29039821fb866167c49f3089e7871a)) — rangerxxyy

---

#### XKeen 2.3 Beta (время сборки: 2026-12-29 10:56:59 MSK)

Сборка из [`9cc769d`](https://github.com/jameszeroX/XKeen/commit/9cc769d9e96a997c7ff5e4b35b35ff678e48e4c4).

Скачать: [xkeen.tar.gz](https://github.com/jameszeroX/XKeen/raw/05210bf31e934b9f8b49bb13e02fa7e479e7e5a1/test/xkeen.tar.gz)

Изменения с прошлой сборки: [`a3a7c25...9cc769d`](https://github.com/jameszeroX/XKeen/compare/a3a7c25f6a0c4086ce8c6d12927ed0d2c929a5f9...9cc769d9e96a997c7ff5e4b35b35ff678e48e4c4).

###### Коммиты

- feat(logging): add local rotating journal and opt-out for XKeen service logs ([`045ca4d`](https://github.com/jameszeroX/XKeen/commit/045ca4d1dffe354a46e805805224d571e7a66661)) — rangerxxyy
- feat(logging): cache config, add lock retry, tags and xkeen.json validation ([`c828928`](https://github.com/jameszeroX/XKeen/commit/c82892840ba7d3ad850cea572c4ed0a4fda3989f)) — rangerxxyy
- fix(update): preserve persistent service.log in log_dir/xkeen during update ([`5d89a79`](https://github.com/jameszeroX/XKeen/commit/5d89a799b309cbbe6dd1c3ebc9093e2371657b1b)) — rangerxxyy
- refactor(logging): inline compact _xkeen_journal into S05xkeen and proxy.sh without .xkeen import ([`648627c`](https://github.com/jameszeroX/XKeen/commit/648627c008753c5236a7f3259e068c87bd4fec52)) — rangerxxyy
- refactor(logging): reuse log_dir/xkeen_config, fallback invalid values to defaults, drop SC2086 comment ([`49035ac`](https://github.com/jameszeroX/XKeen/commit/49035ac65d2642475f1d70898c061347b20e9f51)) — rangerxxyy
- refactor(logging): replace hardcoded log dir in 02_balancer_control.sh ([`9cc769d`](https://github.com/jameszeroX/XKeen/commit/9cc769d9e96a997c7ff5e4b35b35ff678e48e4c4)) — rangerxxyy

---

#### XKeen 2.3 Beta (время сборки: 2026-12-28 15:57:58 MSK)

Сборка из [`d266c4f`](https://github.com/jameszeroX/XKeen/commit/d266c4f0f725fde5befd98106858bcf2f8053254).

Скачать: [xkeen.tar.gz](https://github.com/jameszeroX/XKeen/raw/a3a7c25f6a0c4086ce8c6d12927ed0d2c929a5f9/test/xkeen.tar.gz)

Изменения с прошлой сборки: [`f365f9b...d266c4f`](https://github.com/jameszeroX/XKeen/compare/f365f9bfa5a4e5186781e54849fe5589eecb8892...d266c4f0f725fde5befd98106858bcf2f8053254).

###### Коммиты

- Apply proxy rules synchronously on hold restart #336 ([`d266c4f`](https://github.com/jameszeroX/XKeen/commit/d266c4f0f725fde5befd98106858bcf2f8053254)) — jameszeroX

---

#### XKeen 2.3 Beta (время сборки: 2026-12-28 12:09:03 MSK)

Сборка из [`85b30cc`](https://github.com/jameszeroX/XKeen/commit/85b30cce740db9bfb5b2fa3da567f62ff7fa4d87).

Скачать: [xkeen.tar.gz](https://github.com/jameszeroX/XKeen/raw/f365f9bfa5a4e5186781e54849fe5589eecb8892/test/xkeen.tar.gz)

Изменения с прошлой сборки: [`6dd655c...85b30cc`](https://github.com/jameszeroX/XKeen/compare/6dd655cb03193dac6149bbc71e3e7404a80f97f7...85b30cce740db9bfb5b2fa3da567f62ff7fa4d87).

###### Коммиты

- Simplify load_ipset via shared helper ([`85b30cc`](https://github.com/jameszeroX/XKeen/commit/85b30cce740db9bfb5b2fa3da567f62ff7fa4d87)) — jameszeroX

---

#### XKeen 2.3 Beta (время сборки: 2026-12-28 09:56:42 MSK)

Сборка из [`8ad399c`](https://github.com/jameszeroX/XKeen/commit/8ad399cc618ae390ddbbf0f0cbbf0636ae010769).

Скачать: [xkeen.tar.gz](https://github.com/jameszeroX/XKeen/raw/6dd655cb03193dac6149bbc71e3e7404a80f97f7/test/xkeen.tar.gz)

Изменения с прошлой сборки: [`267a4e0...8ad399c`](https://github.com/jameszeroX/XKeen/compare/267a4e07233c3f78653ceb145060470784af4a1b...8ad399cc618ae390ddbbf0f0cbbf0636ae010769).

###### Коммиты

- fix(killswitch): закрытие окна утечки трафика в WAN при сбое и restart ([`8ad399c`](https://github.com/jameszeroX/XKeen/commit/8ad399cc618ae390ddbbf0f0cbbf0636ae010769)) — jameszeroX

---

#### XKeen 2.3 Beta (время сборки: 2026-12-27 19:07:28 MSK)

Сборка из [`9748b72`](https://github.com/jameszeroX/XKeen/commit/9748b725c0071af39ce0089f3801bd7cc5ddb19f).

Скачать: [xkeen.tar.gz](https://github.com/jameszeroX/XKeen/raw/267a4e07233c3f78653ceb145060470784af4a1b/test/xkeen.tar.gz)

Изменения с прошлой сборки: [`d102fc6...9748b72`](https://github.com/jameszeroX/XKeen/compare/d102fc62ea5e47db853473a47efea5d0c62bf34e...9748b725c0071af39ce0089f3801bd7cc5ddb19f).

###### Коммиты

- Понизить уровень ошибки netfilter-хука #334 ([`9748b72`](https://github.com/jameszeroX/XKeen/commit/9748b725c0071af39ce0089f3801bd7cc5ddb19f)) — jameszeroX

---

#### XKeen 2.3 Beta (время сборки: 2026-12-27 18:26:06 MSK)

Сборка из [`21b078f`](https://github.com/jameszeroX/XKeen/commit/21b078f9c2572440b2a289a296a22c8d5743c8cd).

Скачать: [xkeen.tar.gz](https://github.com/jameszeroX/XKeen/raw/d102fc62ea5e47db853473a47efea5d0c62bf34e/test/xkeen.tar.gz)

Изменения с прошлой сборки: [`e990fd0...21b078f`](https://github.com/jameszeroX/XKeen/compare/e990fd0025e93db9f98a3a54c665624dde9f4dd3...21b078f9c2572440b2a289a296a22c8d5743c8cd).

###### Коммиты

- Harden netfilter rule application and startup ([`21b078f`](https://github.com/jameszeroX/XKeen/commit/21b078f9c2572440b2a289a296a22c8d5743c8cd)) — jameszeroX

---

#### XKeen 2.3 Beta (время сборки: 2026-12-27 18:15:13 MSK)

Сборка из [`2712a13`](https://github.com/jameszeroX/XKeen/commit/2712a13cef3e363e5710a4f69299faf46b59ad2a).

Скачать: [xkeen.tar.gz](https://github.com/jameszeroX/XKeen/raw/e990fd0025e93db9f98a3a54c665624dde9f4dd3/test/xkeen.tar.gz)

Изменения с прошлой сборки: [`73605d2...2712a13`](https://github.com/jameszeroX/XKeen/compare/73605d2a99f707de4ae00d2fc911a7f1a4ee213b...2712a13cef3e363e5710a4f69299faf46b59ad2a).

###### Коммиты

- fix: замки, retry iptables-restore, правила firewall и разбор RCI/Mihomo в S05xkeen ([`96f1bc6`](https://github.com/jameszeroX/XKeen/commit/96f1bc622b0a9b3c29fd39033bcd380bc82937d9)) — インフィニティ
- fix: record the current shell PID in netfilter locks ([`2712a13`](https://github.com/jameszeroX/XKeen/commit/2712a13cef3e363e5710a4f69299faf46b59ad2a)) — rangerxxyy

---

#### XKeen 2.3 Beta (время сборки: 2026-12-27 13:08:20 MSK)

Сборка из [`b905bb5`](https://github.com/jameszeroX/XKeen/commit/b905bb51ec27540eaf64da508bf28cbb74ab0c0b).

Скачать: [xkeen.tar.gz](https://github.com/jameszeroX/XKeen/raw/73605d2a99f707de4ae00d2fc911a7f1a4ee213b/test/xkeen.tar.gz)

Изменения с прошлой сборки: [`616e78e...b905bb5`](https://github.com/jameszeroX/XKeen/compare/616e78e15704026b3050259b533ff4c720ebf94a...b905bb51ec27540eaf64da508bf28cbb74ab0c0b).

###### Коммиты

- fix: загрузчики, geoipset trap/rc, cron, бэкапы и балансировщик -sb ([`86b94e6`](https://github.com/jameszeroX/XKeen/commit/86b94e67ca378e7cdc252de69d8f9d8c81500b3f)) — インフィニティ

---

#### XKeen 2.3 Beta (время сборки: 2026-12-27 12:58:30 MSK)

Сборка из [`34cfb23`](https://github.com/jameszeroX/XKeen/commit/34cfb23b95c1944ac8c7dc242eaf8ab0798cf230).

Скачать: [xkeen.tar.gz](https://github.com/jameszeroX/XKeen/raw/616e78e15704026b3050259b533ff4c720ebf94a/test/xkeen.tar.gz)

Изменения с прошлой сборки: [`30c79ab...34cfb23`](https://github.com/jameszeroX/XKeen/compare/30c79ab7b8f921448b575a34975f4af77990fa36...34cfb23b95c1944ac8c7dc242eaf8ab0798cf230).

###### Коммиты

- fix: валидация CLI, коды возврата, jc_set_path и проверки системы ([`e1aa761`](https://github.com/jameszeroX/XKeen/commit/e1aa7619432a37e1b2112b356fe7533fb472e304)) — インフィニティ

---

#### XKeen 2.3 Beta (время сборки: 2026-12-24 14:20:19 MSK)

Сборка из [`57e1f3a`](https://github.com/jameszeroX/XKeen/commit/57e1f3ad8bfc275004cebfa1d32de30f26b0335e).

Скачать: [xkeen.tar.gz](https://github.com/jameszeroX/XKeen/raw/30c79ab7b8f921448b575a34975f4af77990fa36/test/xkeen.tar.gz)

Изменения с прошлой сборки: [`2795f25...57e1f3a`](https://github.com/jameszeroX/XKeen/compare/2795f2506e3936e18f2143420a57a2a2d4542b63...57e1f3ad8bfc275004cebfa1d32de30f26b0335e).

###### Коммиты

- fix: набор ipset wan_exclude добавлен в цепочку xkeen_force #329 ([`57e1f3a`](https://github.com/jameszeroX/XKeen/commit/57e1f3ad8bfc275004cebfa1d32de30f26b0335e)) — jameszeroX

---

#### XKeen 2.3 Beta (время сборки: 2026-12-24 09:40:05 MSK)

Сборка из [`4865f78`](https://github.com/jameszeroX/XKeen/commit/4865f78963e6314b120552672b61531e7143457d).

Скачать: [xkeen.tar.gz](https://github.com/jameszeroX/XKeen/raw/2795f2506e3936e18f2143420a57a2a2d4542b63/test/xkeen.tar.gz)

Изменения с прошлой сборки: [`231859f...4865f78`](https://github.com/jameszeroX/XKeen/compare/231859f3e24a852657b233e17b361547495baafb...4865f78963e6314b120552672b61531e7143457d).

###### Коммиты

- fix: WAN-адрес роутера в wan_exclude вместо статических исключений ([`4865f78`](https://github.com/jameszeroX/XKeen/commit/4865f78963e6314b120552672b61531e7143457d)) — jameszeroX

---

#### XKeen 2.3 Beta (время сборки: 2026-12-23 18:11:53 MSK)

Сборка из [`14443ce`](https://github.com/jameszeroX/XKeen/commit/14443cec529ccfd07b40b05986c2d8852133b010).

Скачать: [xkeen.tar.gz](https://github.com/jameszeroX/XKeen/raw/231859f3e24a852657b233e17b361547495baafb/test/xkeen.tar.gz)

Изменения с прошлой сборки: [`396cec7...14443ce`](https://github.com/jameszeroX/XKeen/compare/396cec7ecc6bddf342353d38d9d973cb64297066...14443cec529ccfd07b40b05986c2d8852133b010).

###### Коммиты

- Fix backup path in full cleanup prompt ([`14443ce`](https://github.com/jameszeroX/XKeen/commit/14443cec529ccfd07b40b05986c2d8852133b010)) — jameszeroX

---

#### XKeen 2.3 Beta (время сборки: 2026-12-23 08:36:43 MSK)

Сборка из [`17f7b74`](https://github.com/jameszeroX/XKeen/commit/17f7b740aa00db94bd5a233654b3d443930633f6).

Скачать: [xkeen.tar.gz](https://github.com/jameszeroX/XKeen/raw/396cec7ecc6bddf342353d38d9d973cb64297066/test/xkeen.tar.gz)

Изменения с прошлой сборки: [`794a285...17f7b74`](https://github.com/jameszeroX/XKeen/compare/794a2853fbb72c0849fb5f90bd2e226764debe63...17f7b740aa00db94bd5a233654b3d443930633f6).

###### Коммиты

- perf: сокращение числа форков при старте и обновлении ipset ([`17f7b74`](https://github.com/jameszeroX/XKeen/commit/17f7b740aa00db94bd5a233654b3d443930633f6)) — jameszeroX

---

#### XKeen 2.3 Beta (время сборки: 2026-12-22 07:52:42 MSK)

Сборка из [`3bc88fe`](https://github.com/jameszeroX/XKeen/commit/3bc88fe7927f488b4a6a706d320c1a72547eb912).

Скачать: [xkeen.tar.gz](https://github.com/jameszeroX/XKeen/raw/794a2853fbb72c0849fb5f90bd2e226764debe63/test/xkeen.tar.gz)

Изменения с прошлой сборки: [`1bd2be1...3bc88fe`](https://github.com/jameszeroX/XKeen/compare/1bd2be1fbdccabd0dea845a9c738eb47f2091a15...3bc88fe7927f488b4a6a706d320c1a72547eb912).

###### Коммиты

- fix: Kill-switch — state-файл ks.hold, валидация марок, устранение гонок ([`3bc88fe`](https://github.com/jameszeroX/XKeen/commit/3bc88fe7927f488b4a6a706d320c1a72547eb912)) — jameszeroX

---

#### XKeen 2.3 Beta (время сборки: 2026-12-21 21:13:13 MSK)

Сборка из [`f1c8cc6`](https://github.com/jameszeroX/XKeen/commit/f1c8cc6093f57168cdfbbac60805bee3c1abad9e).

Скачать: [xkeen.tar.gz](https://github.com/jameszeroX/XKeen/raw/1bd2be1fbdccabd0dea845a9c738eb47f2091a15/test/xkeen.tar.gz)

Изменения с прошлой сборки: [`9d76d5c...f1c8cc6`](https://github.com/jameszeroX/XKeen/compare/9d76d5c0c300b4da5aae2b95fe05241ab69054a3...f1c8cc6093f57168cdfbbac60805bee3c1abad9e).

###### Коммиты

- Не перезапускать ядро после -ug, когда это не требуется ([`f1c8cc6`](https://github.com/jameszeroX/XKeen/commit/f1c8cc6093f57168cdfbbac60805bee3c1abad9e)) — jameszeroX

---

#### XKeen 2.3 Beta (время сборки: 2026-12-21 08:25:53 MSK)

Сборка из [`ee05224`](https://github.com/jameszeroX/XKeen/commit/ee052242f4abb08ac454aff8d22dccee952794fd).

Скачать: [xkeen.tar.gz](https://github.com/jameszeroX/XKeen/raw/9d76d5c0c300b4da5aae2b95fe05241ab69054a3/test/xkeen.tar.gz)

Изменения с прошлой сборки: [`6f82644...ee05224`](https://github.com/jameszeroX/XKeen/compare/6f826449801deff40952627043678a39948abfb2...ee052242f4abb08ac454aff8d22dccee952794fd).

###### Коммиты

- fix: экранирование вывода, гонки замков и устойчивый разбор данных ([`ee05224`](https://github.com/jameszeroX/XKeen/commit/ee052242f4abb08ac454aff8d22dccee952794fd)) — jameszeroX

---

#### XKeen 2.3 Beta (время сборки: 2026-12-20 14:41:39 MSK)

Сборка из [`e7789d3`](https://github.com/jameszeroX/XKeen/commit/e7789d3687e589267378ed548ee14befe8b38ed8).

Скачать: [xkeen.tar.gz](https://github.com/jameszeroX/XKeen/raw/6f826449801deff40952627043678a39948abfb2/test/xkeen.tar.gz)

Изменения с прошлой сборки: [`d055f43...e7789d3`](https://github.com/jameszeroX/XKeen/compare/d055f4384851b086222cd302dff1f7b8842754ed...e7789d3687e589267378ed548ee14befe8b38ed8).

###### Коммиты

- fix: do not fail clean_firewall when ipset destroy is blocked externally ([`e7789d3`](https://github.com/jameszeroX/XKeen/commit/e7789d3687e589267378ed548ee14befe8b38ed8)) — Dmitry Avdonkin

---

#### XKeen 2.3 Beta (время сборки: 2026-12-18 12:00:00 MSK)

Сборка из [`6084cdf`](https://github.com/jameszeroX/XKeen/commit/6084cdfb3b331bc7801abca9db6208c9138c1460).

Скачать: [xkeen.tar.gz](https://github.com/jameszeroX/XKeen/raw/d055f4384851b086222cd302dff1f7b8842754ed/test/xkeen.tar.gz)

Изменения с прошлой сборки: [`3f11318...6084cdf`](https://github.com/jameszeroX/XKeen/compare/3f11318e4d51b54590494000765295d59169d5fc...6084cdfb3b331bc7801abca9db6208c9138c1460).

###### Коммиты

- Fix: replace dev build with stable on same version ([`6084cdf`](https://github.com/jameszeroX/XKeen/commit/6084cdfb3b331bc7801abca9db6208c9138c1460)) — jameszeroX

---

#### XKeen 2.3 Beta (время сборки: 2026-12-18 08:12:12 MSK)

Сборка из [`ceb2b84`](https://github.com/jameszeroX/XKeen/commit/ceb2b84ba348a00db2612e3e31baa141b80e166b).

Скачать: [xkeen.tar.gz](https://github.com/jameszeroX/XKeen/raw/3f11318e4d51b54590494000765295d59169d5fc/test/xkeen.tar.gz)

Изменения с прошлой сборки: [`96ab291...ceb2b84`](https://github.com/jameszeroX/XKeen/compare/96ab291b0b5703e947b7283a40db0d895b850418...ceb2b84ba348a00db2612e3e31baa141b80e166b).

###### Коммиты

- Feat: независимый режим xkeen_full/DSCP 61 ([`ceb2b84`](https://github.com/jameszeroX/XKeen/commit/ceb2b84ba348a00db2612e3e31baa141b80e166b)) — jameszeroX

---

#### XKeen 2.3 Beta (время сборки: 2026-12-17 13:03:36 MSK)

Сборка из [`2f8bae1`](https://github.com/jameszeroX/XKeen/commit/2f8bae15c5aaf59bc3b94649699a4799e77ceb06).

Скачать: [xkeen.tar.gz](https://github.com/jameszeroX/XKeen/raw/96ab291b0b5703e947b7283a40db0d895b850418/test/xkeen.tar.gz)

Изменения с прошлой сборки: [`8a5b9fb...2f8bae1`](https://github.com/jameszeroX/XKeen/compare/8a5b9fba49dfaa74f55f4c5695e92f5a7311115f...2f8bae15c5aaf59bc3b94649699a4799e77ceb06).

###### Коммиты

- Bump version to 2.3 Beta ([`2f8bae1`](https://github.com/jameszeroX/XKeen/commit/2f8bae15c5aaf59bc3b94649699a4799e77ceb06)) — jameszeroX

---

#### XKeen 2.2 Stable (время сборки: 2026-12-17 11:51:24 MSK)

Сборка из [`23f7c89`](https://github.com/jameszeroX/XKeen/commit/23f7c8978b1784107ec0b13ccaea5864778d0608).

Скачать: [xkeen.tar.gz](https://github.com/jameszeroX/XKeen/raw/8a5b9fba49dfaa74f55f4c5695e92f5a7311115f/test/xkeen.tar.gz)

Изменения с прошлой сборки: [`bbbd921...23f7c89`](https://github.com/jameszeroX/XKeen/compare/bbbd921259c0905c7b1bd2c3073dcb11e4e7ded0...23f7c8978b1784107ec0b13ccaea5864778d0608).

###### Коммиты

- XKeen 2.2 Release ([`23f7c89`](https://github.com/jameszeroX/XKeen/commit/23f7c8978b1784107ec0b13ccaea5864778d0608)) — jameszeroX

---

#### XKeen 2.2 Beta (время сборки: 2026-12-15 09:42:29 MSK)

Сборка из [`9bbc7b3`](https://github.com/jameszeroX/XKeen/commit/9bbc7b340155d484e52df842b77da2335be4bdd9).

Скачать: [xkeen.tar.gz](https://github.com/jameszeroX/XKeen/raw/bbbd921259c0905c7b1bd2c3073dcb11e4e7ded0/test/xkeen.tar.gz)

Изменения с прошлой сборки: [`042895b...9bbc7b3`](https://github.com/jameszeroX/XKeen/compare/042895bb4f960664a868a809e379896fc6e9da99...9bbc7b340155d484e52df842b77da2335be4bdd9).

###### Коммиты

- Add configurable DNS and AdGuard ports ([`9bbc7b3`](https://github.com/jameszeroX/XKeen/commit/9bbc7b340155d484e52df842b77da2335be4bdd9)) — jameszeroX

---

#### XKeen 2.2 Beta (время сборки: 2026-12-14 16:05:18 MSK)

Сборка из [`f68f82f`](https://github.com/jameszeroX/XKeen/commit/f68f82fb9326b3f6c8e1a39253f12aa619ead6eb).

Скачать: [xkeen.tar.gz](https://github.com/jameszeroX/XKeen/raw/042895bb4f960664a868a809e379896fc6e9da99/test/xkeen.tar.gz)

Изменения с прошлой сборки: [`716e706...f68f82f`](https://github.com/jameszeroX/XKeen/compare/716e706821fa61017787fa6e46bdf46362410022...f68f82fb9326b3f6c8e1a39253f12aa619ead6eb).

###### Коммиты

- Remove KeeneticOS version from -v output ([`f68f82f`](https://github.com/jameszeroX/XKeen/commit/f68f82fb9326b3f6c8e1a39253f12aa619ead6eb)) — jameszeroX

---

#### XKeen 2.2 Beta (время сборки: 2026-12-14 11:27:31 MSK)

Сборка из [`f3af04c`](https://github.com/jameszeroX/XKeen/commit/f3af04c74169581418935935617ffacb1bbf2fb3).

Скачать: [xkeen.tar.gz](https://github.com/jameszeroX/XKeen/raw/716e706821fa61017787fa6e46bdf46362410022/test/xkeen.tar.gz)

Изменения с прошлой сборки: [`cdd5af1...f3af04c`](https://github.com/jameszeroX/XKeen/compare/cdd5af1608ee0ea7d963ac4e3b7c58190e721dac...f3af04c74169581418935935617ffacb1bbf2fb3).

###### Коммиты

- Replace firmware title with normalized release ([`f3af04c`](https://github.com/jameszeroX/XKeen/commit/f3af04c74169581418935935617ffacb1bbf2fb3)) — jameszeroX

---

#### XKeen 2.2 Beta (время сборки: 2026-12-14 09:40:32 MSK)

Сборка из [`5cdbe14`](https://github.com/jameszeroX/XKeen/commit/5cdbe143a0d5ec66b0f622fa228a655e497e1c32).

Скачать: [xkeen.tar.gz](https://github.com/jameszeroX/XKeen/raw/cdd5af1608ee0ea7d963ac4e3b7c58190e721dac/test/xkeen.tar.gz)

Изменения с прошлой сборки: [`ea32bf0...5cdbe14`](https://github.com/jameszeroX/XKeen/compare/ea32bf00b7378ac93bb525b2350447d466c31c43...5cdbe143a0d5ec66b0f622fa228a655e497e1c32).

###### Коммиты

- Show firmware title and fix offline core install ([`5cdbe14`](https://github.com/jameszeroX/XKeen/commit/5cdbe143a0d5ec66b0f622fa228a655e497e1c32)) — jameszeroX

---

#### XKeen 2.2 Beta (время сборки: 2026-12-12 09:47:54 MSK)

Сборка из [`9532eac`](https://github.com/jameszeroX/XKeen/commit/9532eacbdd8aa1ac38a9dadd2849a7a01509afaa).

Скачать: [xkeen.tar.gz](https://github.com/jameszeroX/XKeen/raw/ea32bf00b7378ac93bb525b2350447d466c31c43/test/xkeen.tar.gz)

Изменения с прошлой сборки: [`ad63c2a...9532eac`](https://github.com/jameszeroX/XKeen/compare/ad63c2a970c1ae6ab09dd9000074ec5f09960580...9532eacbdd8aa1ac38a9dadd2849a7a01509afaa).

###### Коммиты

- Preserve marks on transparent reply traffic ([`da8f635`](https://github.com/jameszeroX/XKeen/commit/da8f6354e8a69e88f4c4ba058f38342ff6349761)) — jameszeroX

---

#### XKeen 2.2 Beta (время сборки: 2026-12-12 09:42:47 MSK)

Сборка из [`fa7650d`](https://github.com/jameszeroX/XKeen/commit/fa7650d6e245caf2a43b0cf8bcab6ae26b6b33bd).

Скачать: [xkeen.tar.gz](https://github.com/jameszeroX/XKeen/raw/ad63c2a970c1ae6ab09dd9000074ec5f09960580/test/xkeen.tar.gz)

Изменения с прошлой сборки: [`b706f64...fa7650d`](https://github.com/jameszeroX/XKeen/compare/b706f6423291608049bd5cacf7f3a3787fff347c...fa7650d6e245caf2a43b0cf8bcab6ae26b6b33bd).

###### Коммиты

- Restore TProxy rules before NAT rules #324 ([`fa7650d`](https://github.com/jameszeroX/XKeen/commit/fa7650d6e245caf2a43b0cf8bcab6ae26b6b33bd)) — jameszeroX

---

#### XKeen 2.2 Beta (время сборки: 2026-12-10 12:04:44 MSK)

Сборка из [`a9f6870`](https://github.com/jameszeroX/XKeen/commit/a9f6870d5c92953ba994298476a29a0d169cbede).

Скачать: [xkeen.tar.gz](https://github.com/jameszeroX/XKeen/raw/b706f6423291608049bd5cacf7f3a3787fff347c/test/xkeen.tar.gz)

Изменения с прошлой сборки: [`29b7ec0...a9f6870`](https://github.com/jameszeroX/XKeen/compare/29b7ec0578e6bacc0851f920438de80dff964bd9...a9f6870d5c92953ba994298476a29a0d169cbede).

###### Коммиты

- Update xkeen ([`a9f6870`](https://github.com/jameszeroX/XKeen/commit/a9f6870d5c92953ba994298476a29a0d169cbede)) — jameszeroX

---

#### XKeen 2.2 Beta (время сборки: 2026-12-07 16:04:10 MSK)

Сборка из [`533eb43`](https://github.com/jameszeroX/XKeen/commit/533eb438745fc7f6c308767e7d19556e0f264583).

Скачать: [xkeen.tar.gz](https://github.com/jameszeroX/XKeen/raw/29b7ec0578e6bacc0851f920438de80dff964bd9/test/xkeen.tar.gz)

Изменения с прошлой сборки: [`26dd3fd...533eb43`](https://github.com/jameszeroX/XKeen/compare/26dd3fd52c00ec50dadb152639a033dd2235536e...533eb438745fc7f6c308767e7d19556e0f264583).

###### Коммиты

- Fix rundir variable name in init register script ([`533eb43`](https://github.com/jameszeroX/XKeen/commit/533eb438745fc7f6c308767e7d19556e0f264583)) — jameszeroX

---

#### XKeen 2.2 Beta (время сборки: 2026-12-07 08:23:36 MSK)

Сборка из [`cb2a7ae`](https://github.com/jameszeroX/XKeen/commit/cb2a7ae0726c20b604ec722355ec136598bd49e6).

Скачать: [xkeen.tar.gz](https://github.com/jameszeroX/XKeen/raw/26dd3fd52c00ec50dadb152639a033dd2235536e/test/xkeen.tar.gz)

Изменения с прошлой сборки: [`e4b0cf3...cb2a7ae`](https://github.com/jameszeroX/XKeen/compare/e4b0cf3103dc5262ed66b32aaf730b01c01fe13a...cb2a7ae0726c20b604ec722355ec136598bd49e6).

###### Коммиты

- Support three-option choice_menu with cancel ([`cb2a7ae`](https://github.com/jameszeroX/XKeen/commit/cb2a7ae0726c20b604ec722355ec136598bd49e6)) — jameszeroX

---

#### XKeen 2.2 Beta (время сборки: 2026-12-03 08:05:54 MSK)

Сборка из [`368af73`](https://github.com/jameszeroX/XKeen/commit/368af7358b594a42b11cc05132b0f1b088da12e2).

Скачать: [xkeen.tar.gz](https://github.com/jameszeroX/XKeen/raw/e4b0cf3103dc5262ed66b32aaf730b01c01fe13a/test/xkeen.tar.gz)

Изменения с прошлой сборки: [`86c741e...368af73`](https://github.com/jameszeroX/XKeen/compare/86c741edfc305419a6b0a41cbce7aafd13a86af7...368af7358b594a42b11cc05132b0f1b088da12e2).

###### Коммиты

- Отложенный запуск XKeen при холодном старте роутера ([`368af73`](https://github.com/jameszeroX/XKeen/commit/368af7358b594a42b11cc05132b0f1b088da12e2)) — jameszeroX

---

#### XKeen 2.2 Beta (время сборки: 2026-12-02 07:54:29 MSK)

Сборка из [`e29d069`](https://github.com/jameszeroX/XKeen/commit/e29d069a9883450c8ab1432b823e961f2c107bed).

Скачать: [xkeen.tar.gz](https://github.com/jameszeroX/XKeen/raw/86c741edfc305419a6b0a41cbce7aafd13a86af7/test/xkeen.tar.gz)

Изменения с прошлой сборки: [`cdb48a3...e29d069`](https://github.com/jameszeroX/XKeen/compare/cdb48a320dbf45bfbace1f02e5342fd5ecc24091...e29d069a9883450c8ab1432b823e961f2c107bed).

###### Коммиты

- Improve core removal logic, and drop a redundant `proxy_status` check in the restart path #321 ([`e29d069`](https://github.com/jameszeroX/XKeen/commit/e29d069a9883450c8ab1432b823e961f2c107bed)) — jameszeroX

---

#### XKeen 2.2 Beta (время сборки: 2026-11-30 08:31:49 MSK)

Сборка из [`caae001`](https://github.com/jameszeroX/XKeen/commit/caae001a3751776d304204d03c54bfe69213b7f3).

Скачать: [xkeen.tar.gz](https://github.com/jameszeroX/XKeen/raw/cdb48a320dbf45bfbace1f02e5342fd5ecc24091/test/xkeen.tar.gz)

Изменения с прошлой сборки: [`f1c86da...caae001`](https://github.com/jameszeroX/XKeen/compare/f1c86da242b7645103026e51293d5a5e3e1ef98c...caae001a3751776d304204d03c54bfe69213b7f3).

###### Коммиты

- Add optional init script arg to backup check ([`caae001`](https://github.com/jameszeroX/XKeen/commit/caae001a3751776d304204d03c54bfe69213b7f3)) — jameszeroX

---

#### XKeen 2.2 Beta (время сборки: 2026-11-30 08:15:52 MSK)

Сборка из [`ab0a49c`](https://github.com/jameszeroX/XKeen/commit/ab0a49cd67b02f00714ec55e798ea045ca0cde0c).

Скачать: [xkeen.tar.gz](https://github.com/jameszeroX/XKeen/raw/f1c86da242b7645103026e51293d5a5e3e1ef98c/test/xkeen.tar.gz)

Изменения с прошлой сборки: [`d8be5fd...ab0a49c`](https://github.com/jameszeroX/XKeen/compare/d8be5fdca044f6b5800748dd7fa41ffac3c938f8...ab0a49cd67b02f00714ec55e798ea045ca0cde0c).

###### Коммиты

- Add configurable backups_dir setting ([`ab0a49c`](https://github.com/jameszeroX/XKeen/commit/ab0a49cd67b02f00714ec55e798ea045ca0cde0c)) — jameszeroX

---

#### XKeen 2.2 Beta (время сборки: 2026-11-28 11:05:22 MSK)

Сборка из [`6db5582`](https://github.com/jameszeroX/XKeen/commit/6db55828aae29671482fccfdc97b33f69ab41517).

Скачать: [xkeen.tar.gz](https://github.com/jameszeroX/XKeen/raw/d8be5fdca044f6b5800748dd7fa41ffac3c938f8/test/xkeen.tar.gz)

Изменения с прошлой сборки: [`501f6fa...6db5582`](https://github.com/jameszeroX/XKeen/compare/501f6fa3807647fc9b726fbebd183da2dc82cc80...6db55828aae29671482fccfdc97b33f69ab41517).

###### Коммиты

- Hide size-check messages when size is unknown ([`6db5582`](https://github.com/jameszeroX/XKeen/commit/6db55828aae29671482fccfdc97b33f69ab41517)) — jameszeroX

---

#### XKeen 2.2 Beta (время сборки: 2026-11-27 09:24:58 MSK)

Сборка из [`e0b8983`](https://github.com/jameszeroX/XKeen/commit/e0b89834326407c34b487a3efb0d25ab82daf05a).

Скачать: [xkeen.tar.gz](https://github.com/jameszeroX/XKeen/raw/501f6fa3807647fc9b726fbebd183da2dc82cc80/test/xkeen.tar.gz)

Изменения с прошлой сборки: [`806f98d...e0b8983`](https://github.com/jameszeroX/XKeen/compare/806f98d9d9588acd91af58ea4a5b61bfb80d6246...e0b89834326407c34b487a3efb0d25ab82daf05a).

###### Коммиты

- Enforce SHA-256 mismatch as failure ([`a1ceb62`](https://github.com/jameszeroX/XKeen/commit/a1ceb62844f0f2688cf12a69af8bdda8b33ba20a)) — jameszeroX
- Rename proxy-client wording to XKeen/core ([`e0b8983`](https://github.com/jameszeroX/XKeen/commit/e0b89834326407c34b487a3efb0d25ab82daf05a)) — jameszeroX

---

#### XKeen 2.2 Beta (время сборки: 2026-11-26 13:01:00 MSK)

Сборка из [`639a19e`](https://github.com/jameszeroX/XKeen/commit/639a19ed84b6fd33abeab819e20e2f9fe7132cb8).

Скачать: [xkeen.tar.gz](https://github.com/jameszeroX/XKeen/raw/806f98d9d9588acd91af58ea4a5b61bfb80d6246/test/xkeen.tar.gz)

Изменения с прошлой сборки: [`caae8ea...639a19e`](https://github.com/jameszeroX/XKeen/compare/caae8ea57bba61281da4a12e85c8145005fabe20...639a19ed84b6fd33abeab819e20e2f9fe7132cb8).

###### Коммиты

- Harden temp dirs, config install, SHA-256 checks ([`639a19e`](https://github.com/jameszeroX/XKeen/commit/639a19ed84b6fd33abeab819e20e2f9fe7132cb8)) — jameszeroX

---

#### XKeen 2.2 Beta (время сборки: 2026-11-25 08:08:00 MSK)

Сборка из [`5031af7`](https://github.com/jameszeroX/XKeen/commit/5031af7cec604bd515bd7d8cdcfd2f798416c2bb).

Скачать: [xkeen.tar.gz](https://github.com/jameszeroX/XKeen/raw/caae8ea57bba61281da4a12e85c8145005fabe20/test/xkeen.tar.gz)

Изменения с прошлой сборки: [`04a51f0...5031af7`](https://github.com/jameszeroX/XKeen/compare/04a51f0c4a9be1d97901f980bfd0ba319748123c...5031af7cec604bd515bd7d8cdcfd2f798416c2bb).

###### Коммиты

- Не отдавать в TPROXY ответные пакеты непроксируемых соединений ([`5031af7`](https://github.com/jameszeroX/XKeen/commit/5031af7cec604bd515bd7d8cdcfd2f798416c2bb)) — Dv2Corn

---

#### XKeen 2.2 Beta (время сборки: 2026-11-22 17:08:17 MSK)

Сборка из [`d05a67e`](https://github.com/jameszeroX/XKeen/commit/d05a67e3b6019eb07dbec53ed507119ce8aa5201).

Скачать: [xkeen.tar.gz](https://github.com/jameszeroX/XKeen/raw/04a51f0c4a9be1d97901f980bfd0ba319748123c/test/xkeen.tar.gz)

Изменения с прошлой сборки: [`167ccd0...d05a67e`](https://github.com/jameszeroX/XKeen/compare/167ccd021a6ab579b048924d55f3c852c170e2af...d05a67e3b6019eb07dbec53ed507119ce8aa5201).

###### Коммиты

- Support PBR-only custom policies ([`d05a67e`](https://github.com/jameszeroX/XKeen/commit/d05a67e3b6019eb07dbec53ed507119ce8aa5201)) — jameszeroX

---

#### XKeen 2.2 Beta (время сборки: 2026-11-22 16:54:37 MSK)

Сборка из [`10b4c8c`](https://github.com/jameszeroX/XKeen/commit/10b4c8c67303ec6a3273aeec1df286e043f6f3a5).

Скачать: [xkeen.tar.gz](https://github.com/jameszeroX/XKeen/raw/167ccd021a6ab579b048924d55f3c852c170e2af/test/xkeen.tar.gz)

Изменения с прошлой сборки: [`5299dc3...10b4c8c`](https://github.com/jameszeroX/XKeen/compare/5299dc318cf7759bdb5f09764101e7502d8bf3e9...10b4c8c67303ec6a3273aeec1df286e043f6f3a5).

###### Коммиты

- Use configured names for PBR policies ([`10b4c8c`](https://github.com/jameszeroX/XKeen/commit/10b4c8c67303ec6a3273aeec1df286e043f6f3a5)) — jameszeroX

---

#### XKeen 2.2 Beta (время сборки: 2026-11-22 14:20:32 MSK)

Сборка из [`6d28ec3`](https://github.com/jameszeroX/XKeen/commit/6d28ec3001c90998c2f817babdccad8df41543ac).

Скачать: [xkeen.tar.gz](https://github.com/jameszeroX/XKeen/raw/5299dc318cf7759bdb5f09764101e7502d8bf3e9/test/xkeen.tar.gz)

Изменения с прошлой сборки: [`ca4e4f7...6d28ec3`](https://github.com/jameszeroX/XKeen/compare/ca4e4f790bad6a9a4b6d3de30e96b23d358d6ced...6d28ec3001c90998c2f817babdccad8df41543ac).

###### Коммиты

- Fix: firmware RCI auth handling ([`6d28ec3`](https://github.com/jameszeroX/XKeen/commit/6d28ec3001c90998c2f817babdccad8df41543ac)) — jameszeroX

---

#### XKeen 2.2 Beta (время сборки: 2026-11-21 12:20:57 MSK)

Сборка из [`dfd7a8a`](https://github.com/jameszeroX/XKeen/commit/dfd7a8aa7d40bbb7c366fd9b61a503015e13ed3c).

Скачать: [xkeen.tar.gz](https://github.com/jameszeroX/XKeen/raw/ca4e4f790bad6a9a4b6d3de30e96b23d358d6ced/test/xkeen.tar.gz)

Изменения с прошлой сборки: [`c3515ff...dfd7a8a`](https://github.com/jameszeroX/XKeen/compare/c3515ffef928065836c718ae9a63c755c72204eb...dfd7a8aa7d40bbb7c366fd9b61a503015e13ed3c).

###### Коммиты

- fix(netfilter): report cleanup and deny sync failures ([`dfd7a8a`](https://github.com/jameszeroX/XKeen/commit/dfd7a8aa7d40bbb7c366fd9b61a503015e13ed3c)) — rangerxxyy

---

#### XKeen 2.2 Beta (время сборки: 2026-11-21 12:04:14 MSK)

Сборка из [`0a722cd`](https://github.com/jameszeroX/XKeen/commit/0a722cd25ce4f5f578385bfeab7e01deba8a1f07).

Скачать: [xkeen.tar.gz](https://github.com/jameszeroX/XKeen/raw/c3515ffef928065836c718ae9a63c755c72204eb/test/xkeen.tar.gz)

Изменения с прошлой сборки: [`c277661...0a722cd`](https://github.com/jameszeroX/XKeen/compare/c277661b95e57453275ded133b03e124173f7d9b...0a722cd25ce4f5f578385bfeab7e01deba8a1f07).

###### Коммиты

- fix(cli): report cron, port, and update failures ([`56aa607`](https://github.com/jameszeroX/XKeen/commit/56aa6076bd4bb4a64b6fb8f83dd2eeb9baa3ecce)) — rangerxxyy

---

#### XKeen 2.2 Beta (время сборки: 2026-11-20 19:32:47 MSK)

Сборка из [`f856689`](https://github.com/jameszeroX/XKeen/commit/f856689814aff65edd1296d9a0440ca203e17561).

Скачать: [xkeen.tar.gz](https://github.com/jameszeroX/XKeen/raw/c277661b95e57453275ded133b03e124173f7d9b/test/xkeen.tar.gz)

Изменения с прошлой сборки: [`ee282bb...f856689`](https://github.com/jameszeroX/XKeen/compare/ee282bb537bd4b487d353cafc642438937e15cf2...f856689814aff65edd1296d9a0440ca203e17561).

###### Коммиты

- fix(balancer): propagate cron publication failures ([`f856689`](https://github.com/jameszeroX/XKeen/commit/f856689814aff65edd1296d9a0440ca203e17561)) — rangerxxyy

---

#### XKeen 2.2 Beta (время сборки: 2026-11-20 19:30:02 MSK)

Сборка из [`dc41e40`](https://github.com/jameszeroX/XKeen/commit/dc41e400190c967f6e96561bffff4a07cf6c5a29).

Скачать: [xkeen.tar.gz](https://github.com/jameszeroX/XKeen/raw/ee282bb537bd4b487d353cafc642438937e15cf2/test/xkeen.tar.gz)

Изменения с прошлой сборки: [`c6b9fc2...dc41e40`](https://github.com/jameszeroX/XKeen/compare/c6b9fc28e287e0752b42bc1cc8208964516f2858...dc41e400190c967f6e96561bffff4a07cf6c5a29).

###### Коммиты

- fix(ipset): propagate GeoIPSET load failures ([`bfcca42`](https://github.com/jameszeroX/XKeen/commit/bfcca42470cd4971617ddcd7248b9246455ab596)) — rangerxxyy
- fix(ipset): propagate install command failures ([`045cbf0`](https://github.com/jameszeroX/XKeen/commit/045cbf036750ae6efc690f6c23125ca37284859a)) — rangerxxyy

---

#### XKeen 2.2 Beta (время сборки: 2026-11-20 13:55:29 MSK)

Сборка из [`f16ff15`](https://github.com/jameszeroX/XKeen/commit/f16ff152f4b4096945a7770c7441b037c78b9069).

Скачать: [xkeen.tar.gz](https://github.com/jameszeroX/XKeen/raw/c6b9fc28e287e0752b42bc1cc8208964516f2858/test/xkeen.tar.gz)

Изменения с прошлой сборки: [`17fe360...f16ff15`](https://github.com/jameszeroX/XKeen/compare/17fe3608f37c8800b418ccbca14df40fd08ba026...f16ff152f4b4096945a7770c7441b037c78b9069).

###### Коммиты

- Refactor IPv6 exclusion and firewall rule logic ([`f16ff15`](https://github.com/jameszeroX/XKeen/commit/f16ff152f4b4096945a7770c7441b037c78b9069)) — jameszeroX

---

#### XKeen 2.2 Beta (время сборки: 2026-11-20 13:50:39 MSK)

Сборка из [`7f8cd15`](https://github.com/jameszeroX/XKeen/commit/7f8cd15ee7f8b73654297e9f4b352ffbb3580326).

Скачать: [xkeen.tar.gz](https://github.com/jameszeroX/XKeen/raw/17fe3608f37c8800b418ccbca14df40fd08ba026/test/xkeen.tar.gz)

Изменения с прошлой сборки: [`5a9b7ec...7f8cd15`](https://github.com/jameszeroX/XKeen/compare/5a9b7ec4d857f43594fa995238037767f774e6a5...7f8cd15ee7f8b73654297e9f4b352ffbb3580326).

###### Коммиты

- fix(ipv6): исключать локальные делегированные префиксы ([`e89043c`](https://github.com/jameszeroX/XKeen/commit/e89043c1ea64d95f19211f8a449ac59bd88c74e4)) — rangerxxyy
- fix(ipv6): preserve DNS interception and use authenticated RCI ([`476f6a0`](https://github.com/jameszeroX/XKeen/commit/476f6a0ef9d53ee1d7207038ac76c656129f3dd5)) — インフィニティ
- fix(ipv6): preserve local TCP bypass in Redirect mode ([`7f8cd15`](https://github.com/jameszeroX/XKeen/commit/7f8cd15ee7f8b73654297e9f4b352ffbb3580326)) — rangerxxyy

---

#### XKeen 2.2 Beta (время сборки: 2026-11-19 12:32:22 MSK)

Сборка из [`ffa6ad7`](https://github.com/jameszeroX/XKeen/commit/ffa6ad7ea64c805fc2fb7137705a9c709d1ed57b).

Скачать: [xkeen.tar.gz](https://github.com/jameszeroX/XKeen/raw/5a9b7ec4d857f43594fa995238037767f774e6a5/test/xkeen.tar.gz)

Изменения с прошлой сборки: [`63670a8...ffa6ad7`](https://github.com/jameszeroX/XKeen/compare/63670a87de00d0cf7cf30619e5959ef9ecb5dcbf...ffa6ad7ea64c805fc2fb7137705a9c709d1ed57b).

###### Коммиты

- Load rci_token in single jq call; fix IPv6 exclude ranges ([`ffa6ad7`](https://github.com/jameszeroX/XKeen/commit/ffa6ad7ea64c805fc2fb7137705a9c709d1ed57b)) — jameszeroX

---

#### XKeen 2.2 Beta (время сборки: 2026-11-18 20:56:48 MSK)

Сборка из [`e55acbe`](https://github.com/jameszeroX/XKeen/commit/e55acbe0f0c0ce2a65ab1e9e27b23b8f20dfdfdf).

Скачать: [xkeen.tar.gz](https://github.com/jameszeroX/XKeen/raw/63670a87de00d0cf7cf30619e5959ef9ecb5dcbf/test/xkeen.tar.gz)

Изменения с прошлой сборки: [`ff47cf0...e55acbe`](https://github.com/jameszeroX/XKeen/compare/ff47cf028260ccb5ea6ab0d58c1369ac64bc0565...e55acbe0f0c0ce2a65ab1e9e27b23b8f20dfdfdf).

###### Коммиты

- Optimize XKeen init startup ([`e55acbe`](https://github.com/jameszeroX/XKeen/commit/e55acbe0f0c0ce2a65ab1e9e27b23b8f20dfdfdf)) — jameszeroX

---

#### XKeen 2.2 Beta (время сборки: 2026-11-18 11:52:44 MSK)

Сборка из [`fde4770`](https://github.com/jameszeroX/XKeen/commit/fde4770abfe8d269ee37e4a7fa0f55f0d9984a88).

Скачать: [xkeen.tar.gz](https://github.com/jameszeroX/XKeen/raw/ff47cf028260ccb5ea6ab0d58c1369ac64bc0565/test/xkeen.tar.gz)

Изменения с прошлой сборки: [`f5539a5...fde4770`](https://github.com/jameszeroX/XKeen/compare/f5539a566320fda50b1628a9fa54c7101c0355d4...fde4770abfe8d269ee37e4a7fa0f55f0d9984a88).

###### Коммиты

- fix(ipv6): report failed NDM settings ([`fde4770`](https://github.com/jameszeroX/XKeen/commit/fde4770abfe8d269ee37e4a7fa0f55f0d9984a88)) — rangerxxyy

---

#### XKeen 2.2 Beta (время сборки: 2026-11-18 11:31:55 MSK)

Сборка из [`3e99f3e`](https://github.com/jameszeroX/XKeen/commit/3e99f3e371ef9153703c8bec6989f7b9cb3a6a78).

Скачать: [xkeen.tar.gz](https://github.com/jameszeroX/XKeen/raw/f5539a566320fda50b1628a9fa54c7101c0355d4/test/xkeen.tar.gz)

Изменения с прошлой сборки: [`d539996...3e99f3e`](https://github.com/jameszeroX/XKeen/compare/d539996742d0c69bb91e9967b61a786bfdc0f001...3e99f3e371ef9153703c8bec6989f7b9cb3a6a78).

###### Коммиты

- Revert "fix(ipset): report IPv4 and IPv6 load failures" ([`e9589d7`](https://github.com/jameszeroX/XKeen/commit/e9589d71d1834dd833710a92aa7f28f22a9a88dc)) — jameszeroX
- Revert "fix(ipset): report GeoIPSET deletion failures" ([`05c7d5d`](https://github.com/jameszeroX/XKeen/commit/05c7d5d737cff68b2509720b907615bf14d040d5)) — jameszeroX
- Revert "fix(ipset): restore caller traps after GeoIP load" ([`36d2b3c`](https://github.com/jameszeroX/XKeen/commit/36d2b3c1319f299fb8ea57b053b3022111709883)) — jameszeroX
- Revert "fix(ip): validate complete IPv4 and IPv6 CIDR records" ([`ec81d47`](https://github.com/jameszeroX/XKeen/commit/ec81d47cfb46ea95eac7bdc0e6c24e399677c364)) — jameszeroX
- Revert "fix(ipset): serialize runtime and install GeoIP updates" ([`293cc7a`](https://github.com/jameszeroX/XKeen/commit/293cc7a346a061036d7f13084150560160efa418)) — jameszeroX
- Revert "fix(ipset): preserve sets on failed runtime load" ([`df5897c`](https://github.com/jameszeroX/XKeen/commit/df5897c5eb1daabe57c74b2b0109ffb2572994d8)) — jameszeroX
- Revert "fix(ipset): keep active GeoIP sets on failed update" ([`3e99f3e`](https://github.com/jameszeroX/XKeen/commit/3e99f3e371ef9153703c8bec6989f7b9cb3a6a78)) — jameszeroX

---

#### XKeen 2.2 Beta (время сборки: 2026-11-18 09:37:44 MSK)

Сборка из [`39e5238`](https://github.com/jameszeroX/XKeen/commit/39e5238e3f78ff69584e60d901f9c6ab97c40206).

Скачать: [xkeen.tar.gz](https://github.com/jameszeroX/XKeen/raw/d539996742d0c69bb91e9967b61a786bfdc0f001/test/xkeen.tar.gz)

Изменения с прошлой сборки: [`d7c1641...39e5238`](https://github.com/jameszeroX/XKeen/compare/d7c16413cd56552385eba034c96bfd991d68772a...39e5238e3f78ff69584e60d901f9c6ab97c40206).

###### Коммиты

- Change installer exit option to 0 ([`39e5238`](https://github.com/jameszeroX/XKeen/commit/39e5238e3f78ff69584e60d901f9c6ab97c40206)) — jameszeroX

---

#### XKeen 2.2 Beta (время сборки: 2026-11-18 08:32:03 MSK)

Сборка из [`96269f8`](https://github.com/jameszeroX/XKeen/commit/96269f841dac1ed783d636a46944e0f4c3d30034).

Скачать: [xkeen.tar.gz](https://github.com/jameszeroX/XKeen/raw/d7c16413cd56552385eba034c96bfd991d68772a/test/xkeen.tar.gz)

Изменения с прошлой сборки: [`d5789a5...96269f8`](https://github.com/jameszeroX/XKeen/compare/d5789a54a0147f54d39e3a43b192fea0706354df...96269f841dac1ed783d636a46944e0f4c3d30034).

###### Коммиты

- fix(rci): отклонять некорректный ответ политики ([`f3f1af0`](https://github.com/jameszeroX/XKeen/commit/f3f1af0a7ca7c8e31e6d969b6a0a34ab819d783a)) — rangerxxyy
- fix(balancer): согласовать выбор и обработку ошибок ([`d895a38`](https://github.com/jameszeroX/XKeen/commit/d895a38ec576c1cab6e7545ddf5dbb742bcc50b7)) — rangerxxyy
- fix(balancer): propagate activation setup failures ([`bd62ae9`](https://github.com/jameszeroX/XKeen/commit/bd62ae9c1e3574ce0debb3bec7aa5df61d9b7c99)) — rangerxxyy
- fix(balancer): clean probe file after API failure ([`8ca74f7`](https://github.com/jameszeroX/XKeen/commit/8ca74f716ce9fe1c7f67b8ca0a2e04d5562dcd42)) — rangerxxyy
- fix(balancer): stop ticks when probe cleanup fails ([`617ae49`](https://github.com/jameszeroX/XKeen/commit/617ae49b5cdfaad89af0e159936a4ff7adf25ce7)) — rangerxxyy
- fix(balancer): validate probe rule before Xray API ([`819d4b5`](https://github.com/jameszeroX/XKeen/commit/819d4b56970b56fb4756d2723f41b0fcf15b8e1a)) — rangerxxyy
- fix(balancer): separate setup from first probe status ([`e1bf834`](https://github.com/jameszeroX/XKeen/commit/e1bf834cf34688718e0c76c1df061e7dd542d006)) — rangerxxyy
- fix(ipset): keep active GeoIP sets on failed update ([`b125a8d`](https://github.com/jameszeroX/XKeen/commit/b125a8deb2870ce04026785824c6346c70c6686a)) — rangerxxyy
- fix(ipset): preserve sets on failed runtime load ([`add8a34`](https://github.com/jameszeroX/XKeen/commit/add8a34fe8117fd2f6e6fe4761645b5d73c9d9e3)) — rangerxxyy
- fix(ipset): serialize runtime and install GeoIP updates ([`0b3c27a`](https://github.com/jameszeroX/XKeen/commit/0b3c27acda2fcaea61d4a62eba28d7cbbe8d2e56)) — rangerxxyy
- fix(ip): validate complete IPv4 and IPv6 CIDR records ([`6d4f889`](https://github.com/jameszeroX/XKeen/commit/6d4f889c891e436b2032350064ba60132ce0ec99)) — rangerxxyy
- fix(ipset): restore caller traps after GeoIP load ([`9f52f80`](https://github.com/jameszeroX/XKeen/commit/9f52f804cc4c33e205da6f9e0c0d4f91ace8cbff)) — rangerxxyy
- fix(ipset): report GeoIPSET deletion failures ([`e15c86c`](https://github.com/jameszeroX/XKeen/commit/e15c86c766fe5e56d77558885241fae5d5b420a5)) — rangerxxyy
- fix(ipset): report IPv4 and IPv6 load failures ([`336e735`](https://github.com/jameszeroX/XKeen/commit/336e735f73745a49aa80e91b62eca455cbe33b07)) — rangerxxyy
- fix(netfilter): preserve live lock on cleanup timeout ([`645bca9`](https://github.com/jameszeroX/XKeen/commit/645bca95af6141bd8fb04ad30b24ee095fd934c9)) — rangerxxyy
- fix(killswitch): report incomplete rule removal ([`cebd7d1`](https://github.com/jameszeroX/XKeen/commit/cebd7d12d473e57b1c26dd0cfa6e0a0c6dd6b5c0)) — rangerxxyy
- fix(restart): retain running core when hold setup fails ([`3807631`](https://github.com/jameszeroX/XKeen/commit/38076310182fa4bfea56bce06759efc281948be0)) — rangerxxyy
- fix(stop): retain proxy when firewall cleanup fails ([`80ff991`](https://github.com/jameszeroX/XKeen/commit/80ff99153d7487b6b507b2b9c3e26f9cc27ea14d)) — rangerxxyy
- fix(install): fail closed when free space is unknown ([`2330478`](https://github.com/jameszeroX/XKeen/commit/23304785dd0d7cafffb436eeb715de5e18c09039)) — rangerxxyy
- fix(install): compare storage warning flag strictly ([`a001dc7`](https://github.com/jameszeroX/XKeen/commit/a001dc7eb40e3523b42e6393505fabccfe42d813)) — rangerxxyy
- fix(install): prompt when free space is unknown ([`9163f72`](https://github.com/jameszeroX/XKeen/commit/9163f72029a9d969b9f485b81b34e1279ddf7c8c)) — rangerxxyy
- fix(monitor): select main Xray process for fd checks ([`2a655ae`](https://github.com/jameszeroX/XKeen/commit/2a655aee8fb4df2d0fe1669841a49dcf29ecb9da)) — rangerxxyy
- fix(cli): keep recovery commands available without RCI ([`295b918`](https://github.com/jameszeroX/XKeen/commit/295b9188d903ecc42f16973a0e556e4c22f19dbd)) — rangerxxyy
- fix(config): read GitHub proxy from exact JSON path ([`0ee1fff`](https://github.com/jameszeroX/XKeen/commit/0ee1fffe88b1664f91a549e459d40ac04df9f37b)) — rangerxxyy
- fix(cli): propagate startup and update failures ([`df5ad81`](https://github.com/jameszeroX/XKeen/commit/df5ad8104a42a2cc39ffe42023c2ab1b95fa2db0)) — rangerxxyy
- fix(cron): preserve cancel state and report start failures ([`937e11f`](https://github.com/jameszeroX/XKeen/commit/937e11fa8235b7d963e09f2c96484b6127e8ecc0)) — rangerxxyy
- fix(opkg): publish registration status atomically ([`ce7358b`](https://github.com/jameszeroX/XKeen/commit/ce7358b94abb8ed7534d5c3777d8b05c9c4f5933)) — rangerxxyy
- fix(core): preserve selection when switch fails ([`df7dac3`](https://github.com/jameszeroX/XKeen/commit/df7dac3a3b70433923ec54eab4ab6f57cf76cfda)) — rangerxxyy
- fix(config): report template installation failures ([`9ce648e`](https://github.com/jameszeroX/XKeen/commit/9ce648e6d83bee0dfc4f9020f0c49837f4038997)) — rangerxxyy
- fix(download): verify selected sources and Yq ([`2dc0eb8`](https://github.com/jameszeroX/XKeen/commit/2dc0eb8c124ab6b2b30a848e55ff2d5394c880f0)) — rangerxxyy
- fix(geofile): verify aliases and report deletion errors ([`70417b0`](https://github.com/jameszeroX/XKeen/commit/70417b0191e6f1fc5eb24a859e18ceafdd1169b0)) — rangerxxyy
- fix(opkg): preserve registration files on write failures ([`f214571`](https://github.com/jameszeroX/XKeen/commit/f2145715ed480cf7746f56d87674fb4c6beb9061)) — rangerxxyy
- fix(opkg): clean staging after list copy errors ([`9b6fad4`](https://github.com/jameszeroX/XKeen/commit/9b6fad4fbcc6a9ff3907633e4adac140735da0ba)) — rangerxxyy
- fix(geofile): report failures and preserve aliases ([`b0a5cb3`](https://github.com/jameszeroX/XKeen/commit/b0a5cb3f03ab25d35a8864fbf28f53fea1f5c05f)) — rangerxxyy
- fix(geofile): detect IPv6 updates and report restart failures ([`c8e9780`](https://github.com/jameszeroX/XKeen/commit/c8e978076e15698ab0f3ec5c4cb4646541b9ae40)) — rangerxxyy
- fix(mihomo): preserve cache when config conversion fails ([`e90bf4e`](https://github.com/jameszeroX/XKeen/commit/e90bf4e8462468d74f83dddf7c2b5cdaeaf78301)) — rangerxxyy
- fix(mihomo): propagate config cache read errors ([`96269f8`](https://github.com/jameszeroX/XKeen/commit/96269f841dac1ed783d636a46944e0f4c3d30034)) — rangerxxyy

---

#### XKeen 2.2 Beta (время сборки: 2026-11-17 15:51:36 MSK)

Сборка из [`0619676`](https://github.com/jameszeroX/XKeen/commit/06196768191b023ebf2079c503e902c245924911).

Скачать: [xkeen.tar.gz](https://github.com/jameszeroX/XKeen/raw/d5789a54a0147f54d39e3a43b192fea0706354df/test/xkeen.tar.gz)

Изменения с прошлой сборки: [`a92aa42...0619676`](https://github.com/jameszeroX/XKeen/compare/a92aa42d3a9e37a0c6da741f4a493b3df2e16b48...06196768191b023ebf2079c503e902c245924911).

###### Коммиты

- Add geofile_symlinks option to xkeen.xray ([`0619676`](https://github.com/jameszeroX/XKeen/commit/06196768191b023ebf2079c503e902c245924911)) — jameszeroX

---

#### XKeen 2.2 Beta (время сборки: 2026-11-17 14:31:08 MSK)

Сборка из [`15b7187`](https://github.com/jameszeroX/XKeen/commit/15b718766b2f6a9ba8121f2a83a3c15fa3870fdf).

Скачать: [xkeen.tar.gz](https://github.com/jameszeroX/XKeen/raw/a92aa42d3a9e37a0c6da741f4a493b3df2e16b48/test/xkeen.tar.gz)

Изменения с прошлой сборки: [`92b556d...15b7187`](https://github.com/jameszeroX/XKeen/compare/92b556d5de3ad2b99315ede876d646d2dbfaef84...15b718766b2f6a9ba8121f2a83a3c15fa3870fdf).

###### Коммиты

- Validate xkeen.json before RCI token setup ([`15b7187`](https://github.com/jameszeroX/XKeen/commit/15b718766b2f6a9ba8121f2a83a3c15fa3870fdf)) — jameszeroX

---

#### XKeen 2.2 Beta (время сборки: 2026-11-17 13:20:00 MSK)

Сборка из [`1f5abd1`](https://github.com/jameszeroX/XKeen/commit/1f5abd11d4d4884bf44b43cf78e5a61675579750).

Скачать: [xkeen.tar.gz](https://github.com/jameszeroX/XKeen/raw/92b556d5de3ad2b99315ede876d646d2dbfaef84/test/xkeen.tar.gz)

Изменения с прошлой сборки: [`25dd8ae...1f5abd1`](https://github.com/jameszeroX/XKeen/compare/25dd8ae7a523b36ab1043bb5e0ab91ec8101dd19...1f5abd11d4d4884bf44b43cf78e5a61675579750).

###### Коммиты

- fix(download): reject curl transfer failures ([`1f5abd1`](https://github.com/jameszeroX/XKeen/commit/1f5abd11d4d4884bf44b43cf78e5a61675579750)) — rangerxxyy

---

#### XKeen 2.2 Beta (время сборки: 2026-11-17 13:17:08 MSK)

Сборка из [`a3bd5b1`](https://github.com/jameszeroX/XKeen/commit/a3bd5b1c1148948ba2cbfeeb4656f9bbf3814111).

Скачать: [xkeen.tar.gz](https://github.com/jameszeroX/XKeen/raw/25dd8ae7a523b36ab1043bb5e0ab91ec8101dd19/test/xkeen.tar.gz)

Изменения с прошлой сборки: [`7b8157d...a3bd5b1`](https://github.com/jameszeroX/XKeen/compare/7b8157db157fe4d0c69240781afd0b799694059f...a3bd5b1c1148948ba2cbfeeb4656f9bbf3814111).

###### Коммиты

- fix(geofile): parse update flag from JSONC ([`19ebe0f`](https://github.com/jameszeroX/XKeen/commit/19ebe0f8d02b2731909e93f5a57185eb2d1e4aba)) — rangerxxyy
- fix(geofile): report user file update failures ([`fccde26`](https://github.com/jameszeroX/XKeen/commit/fccde261586647ad809c5a5cbb98e1fda8f41978)) — rangerxxyy
- fix(geofile): clean temporary user update list ([`a98300b`](https://github.com/jameszeroX/XKeen/commit/a98300b133fe3f1f6c77103fa15877daeac32506)) — rangerxxyy
- fix(geofile): validate user geodata schema before download ([`7767a27`](https://github.com/jameszeroX/XKeen/commit/7767a27615e59aef00461ab878e72a3b84afdda7)) — rangerxxyy
- fix(geofile): support jq builds without regex ([`a3bd5b1`](https://github.com/jameszeroX/XKeen/commit/a3bd5b1c1148948ba2cbfeeb4656f9bbf3814111)) — rangerxxyy

---

#### XKeen 2.2 Beta (время сборки: 2026-11-17 12:29:34 MSK)

Сборка из [`5ee112c`](https://github.com/jameszeroX/XKeen/commit/5ee112c51e868e10c94c8f6b2069f002432c217a).

Скачать: [xkeen.tar.gz](https://github.com/jameszeroX/XKeen/raw/7b8157db157fe4d0c69240781afd0b799694059f/test/xkeen.tar.gz)

Изменения с прошлой сборки: [`a800bb7...5ee112c`](https://github.com/jameszeroX/XKeen/compare/a800bb7365e8435669da090693f5830ca863b033...5ee112c51e868e10c94c8f6b2069f002432c217a).

###### Коммиты

- fix(toggle_param): учитывать только объявления параметров с начала строки #293 ([`5ee112c`](https://github.com/jameszeroX/XKeen/commit/5ee112c51e868e10c94c8f6b2069f002432c217a)) — jameszeroX

---

#### XKeen 2.2 Beta (время сборки: 2026-11-17 10:06:07 MSK)

Сборка из [`7dad7c8`](https://github.com/jameszeroX/XKeen/commit/7dad7c83d0a455663f5899b42663871f15f5a509).

Скачать: [xkeen.tar.gz](https://github.com/jameszeroX/XKeen/raw/a800bb7365e8435669da090693f5830ca863b033/test/xkeen.tar.gz)

Изменения с прошлой сборки: [`cbeed19...7dad7c8`](https://github.com/jameszeroX/XKeen/compare/cbeed190f9f419c97256847188b5825af106c878...7dad7c83d0a455663f5899b42663871f15f5a509).

###### Коммиты

- fix(ports): propagate list publication failures ([`66a2718`](https://github.com/jameszeroX/XKeen/commit/66a271821482b17d316d56514be402867a642b86)) — rangerxxyy
- fix(ports): reject port zero in CLI normalization ([`a366c8b`](https://github.com/jameszeroX/XKeen/commit/a366c8b9d4d53b34b1124918b382c793dd5173df)) — rangerxxyy
- fix(ports): compare numeric intervals for conflicts ([`6767cac`](https://github.com/jameszeroX/XKeen/commit/6767cac60122fe8da16adf2743eac4e2ce2f9dde)) — rangerxxyy
- fix(ports): align CLI and runtime file parsing ([`7dad7c8`](https://github.com/jameszeroX/XKeen/commit/7dad7c83d0a455663f5899b42663871f15f5a509)) — rangerxxyy

---

#### XKeen 2.2 Beta (время сборки: 2026-11-17 10:03:59 MSK)

Сборка из [`5635edf`](https://github.com/jameszeroX/XKeen/commit/5635edf22b20df8e74f3c9fb56adf5f4dff9733b).

Скачать: [xkeen.tar.gz](https://github.com/jameszeroX/XKeen/raw/cbeed190f9f419c97256847188b5825af106c878/test/xkeen.tar.gz)

Изменения с прошлой сборки: [`e2fe283...5635edf`](https://github.com/jameszeroX/XKeen/compare/e2fe283bf3e2ff9768afe9ecabf5d649f854ad00...5635edf22b20df8e74f3c9fb56adf5f4dff9733b).

###### Коммиты

- fix(cron): match exact GeoFile update command ([`5a29520`](https://github.com/jameszeroX/XKeen/commit/5a29520b0d3ab230f97781466e9277e42870bddf)) — rangerxxyy
- fix(cron): verify crond after startup ([`3f87c40`](https://github.com/jameszeroX/XKeen/commit/3f87c40915f7e7155c095d7a5930ca0a40202e83)) — rangerxxyy
- fix(cron): select exact GeoFile update schedule ([`5635edf`](https://github.com/jameszeroX/XKeen/commit/5635edf22b20df8e74f3c9fb56adf5f4dff9733b)) — rangerxxyy

---

#### XKeen 2.2 Beta (время сборки: 2026-11-17 10:02:05 MSK)

Сборка из [`e19f69e`](https://github.com/jameszeroX/XKeen/commit/e19f69e55f15985ff376a3854393908870fbb7ac).

Скачать: [xkeen.tar.gz](https://github.com/jameszeroX/XKeen/raw/e2fe283bf3e2ff9768afe9ecabf5d649f854ad00/test/xkeen.tar.gz)

Изменения с прошлой сборки: [`a2caf77...e19f69e`](https://github.com/jameszeroX/XKeen/compare/a2caf774e2522e95508d11eba40b8c2d2e4e18e2...e19f69e55f15985ff376a3854393908870fbb7ac).

###### Коммиты

- fix(config): report missing toggle parameters ([`e19f69e`](https://github.com/jameszeroX/XKeen/commit/e19f69e55f15985ff376a3854393908870fbb7ac)) — rangerxxyy

---

#### XKeen 2.2 Beta (время сборки: 2026-11-17 09:59:34 MSK)

Сборка из [`2ebc0b8`](https://github.com/jameszeroX/XKeen/commit/2ebc0b8853be49bbf31342ef6c1a67c0daaea8a8).

Скачать: [xkeen.tar.gz](https://github.com/jameszeroX/XKeen/raw/a2caf774e2522e95508d11eba40b8c2d2e4e18e2/test/xkeen.tar.gz)

Изменения с прошлой сборки: [`4213bb7...2ebc0b8`](https://github.com/jameszeroX/XKeen/compare/4213bb7434d4ef583861eb57feda00bb15e08c27...2ebc0b8853be49bbf31342ef6c1a67c0daaea8a8).

###### Коммиты

- fix(opkg): match exact package during unregister ([`2ebc0b8`](https://github.com/jameszeroX/XKeen/commit/2ebc0b8853be49bbf31342ef6c1a67c0daaea8a8)) — rangerxxyy

---

#### XKeen 2.2 Beta (время сборки: 2026-11-17 09:58:32 MSK)

Сборка из [`f9e84d8`](https://github.com/jameszeroX/XKeen/commit/f9e84d801e60010db233f6b32fbc137a3608a5a8).

Скачать: [xkeen.tar.gz](https://github.com/jameszeroX/XKeen/raw/4213bb7434d4ef583861eb57feda00bb15e08c27/test/xkeen.tar.gz)

Изменения с прошлой сборки: [`d2ae60b...f9e84d8`](https://github.com/jameszeroX/XKeen/compare/d2ae60b7a17deae3450d42d99d607b1a427e7368...f9e84d801e60010db233f6b32fbc137a3608a5a8).

###### Коммиты

- fix(packages): propagate dependency preparation failures ([`410f2a3`](https://github.com/jameszeroX/XKeen/commit/410f2a3ec0cf074e4679c0ddcdd2cc08402e6bad)) — rangerxxyy
- fix(packages): restore installed packages missing binaries ([`f9e84d8`](https://github.com/jameszeroX/XKeen/commit/f9e84d801e60010db233f6b32fbc137a3608a5a8)) — rangerxxyy

---

#### XKeen 2.2 Beta (время сборки: 2026-11-17 09:39:13 MSK)

Сборка из [`dca687a`](https://github.com/jameszeroX/XKeen/commit/dca687ab4a1debea696fac274838e8317e337fa6).

Скачать: [xkeen.tar.gz](https://github.com/jameszeroX/XKeen/raw/d2ae60b7a17deae3450d42d99d607b1a427e7368/test/xkeen.tar.gz)

Изменения с прошлой сборки: [`1992af7...dca687a`](https://github.com/jameszeroX/XKeen/compare/1992af7fa9455f43ee856157bd560c719e88efef...dca687ab4a1debea696fac274838e8317e337fa6).

###### Коммиты

- fix(config): read RCI token from its JSON path ([`c79e17b`](https://github.com/jameszeroX/XKeen/commit/c79e17baa957dd2eeb010aa6782e9c78799ee794)) — rangerxxyy

---

#### XKeen 2.2 Beta (время сборки: 2026-11-17 09:27:25 MSK)

Сборка из [`e74aae1`](https://github.com/jameszeroX/XKeen/commit/e74aae1465ccb33b0acdfc3a31446843dde3ed96).

Скачать: [xkeen.tar.gz](https://github.com/jameszeroX/XKeen/raw/1992af7fa9455f43ee856157bd560c719e88efef/test/xkeen.tar.gz)

Изменения с прошлой сборки: [`49c1477...e74aae1`](https://github.com/jameszeroX/XKeen/compare/49c14775becebeea25cd5cdd1591010ae4ffa80c...e74aae1465ccb33b0acdfc3a31446843dde3ed96).

###### Коммиты

- fix(install): abort when init script backup fails ([`e74aae1`](https://github.com/jameszeroX/XKeen/commit/e74aae1465ccb33b0acdfc3a31446843dde3ed96)) — rangerxxyy

---

#### XKeen 2.2 Beta (время сборки: 2026-11-17 09:16:35 MSK)

Сборка из [`61f0d3d`](https://github.com/jameszeroX/XKeen/commit/61f0d3d87df0199ddb9003316bd5b9f166f0d220).

Скачать: [xkeen.tar.gz](https://github.com/jameszeroX/XKeen/raw/49c14775becebeea25cd5cdd1591010ae4ffa80c/test/xkeen.tar.gz)

Изменения с прошлой сборки: [`594dce5...61f0d3d`](https://github.com/jameszeroX/XKeen/compare/594dce59074e83801cc1ca1ed44a163f2cd4b812...61f0d3d87df0199ddb9003316bd5b9f166f0d220).

###### Коммиты

- fix(config): preserve xkeen config on backup failure ([`61f0d3d`](https://github.com/jameszeroX/XKeen/commit/61f0d3d87df0199ddb9003316bd5b9f166f0d220)) — rangerxxyy

---

#### XKeen 2.2 Beta (время сборки: 2026-11-16 13:58:16 MSK)

Сборка из [`2e894c0`](https://github.com/jameszeroX/XKeen/commit/2e894c0904b0e8d7cf820e1d74e149b2a5af9a20).

Скачать: [xkeen.tar.gz](https://github.com/jameszeroX/XKeen/raw/594dce59074e83801cc1ca1ed44a163f2cd4b812/test/xkeen.tar.gz)

Изменения с прошлой сборки: [`a6a8368...2e894c0`](https://github.com/jameszeroX/XKeen/compare/a6a83682e68a41aac32be05cab428ca2dc5251b6...2e894c0904b0e8d7cf820e1d74e149b2a5af9a20).

###### Коммиты

- fix(register): проверять установленный бинарник ([`2e894c0`](https://github.com/jameszeroX/XKeen/commit/2e894c0904b0e8d7cf820e1d74e149b2a5af9a20)) — rangerxxyy

---

#### XKeen 2.2 Beta (время сборки: 2026-11-16 09:54:27 MSK)

Сборка из [`19d7eed`](https://github.com/jameszeroX/XKeen/commit/19d7eeda3ed31996a37f62ec71c944b4cb269db4).

Скачать: [xkeen.tar.gz](https://github.com/jameszeroX/XKeen/raw/a6a83682e68a41aac32be05cab428ca2dc5251b6/test/xkeen.tar.gz)

Изменения с прошлой сборки: [`a3d0cd7...19d7eed`](https://github.com/jameszeroX/XKeen/compare/a3d0cd79ac0ac2d1dc1801366a9fbe3000cdb1fb...19d7eeda3ed31996a37f62ec71c944b4cb269db4).

###### Коммиты

- Add NVMe detection to Entware storage check ([`19d7eed`](https://github.com/jameszeroX/XKeen/commit/19d7eeda3ed31996a37f62ec71c944b4cb269db4)) — jameszeroX

---

#### XKeen 2.2 Beta (время сборки: 2026-11-16 09:29:16 MSK)

Сборка из [`4d64817`](https://github.com/jameszeroX/XKeen/commit/4d64817b151afc7b07a3cbc0d69b9b845f286eb1).

Скачать: [xkeen.tar.gz](https://github.com/jameszeroX/XKeen/raw/a3d0cd79ac0ac2d1dc1801366a9fbe3000cdb1fb/test/xkeen.tar.gz)

Изменения с прошлой сборки: [`e293cd1...4d64817`](https://github.com/jameszeroX/XKeen/compare/e293cd10e08d5895af84a0177487ab22e5f49c61...4d64817b151afc7b07a3cbc0d69b9b845f286eb1).

###### Коммиты

- fix(rci): разбирать токен из JSONC ([`4d64817`](https://github.com/jameszeroX/XKeen/commit/4d64817b151afc7b07a3cbc0d69b9b845f286eb1)) — rangerxxyy

---

#### XKeen 2.2 Beta (время сборки: 2026-11-16 08:58:23 MSK)

Сборка из [`3c385a0`](https://github.com/jameszeroX/XKeen/commit/3c385a03bd46f97a368e01ffcea65559a5bc58af).

Скачать: [xkeen.tar.gz](https://github.com/jameszeroX/XKeen/raw/e293cd10e08d5895af84a0177487ab22e5f49c61/test/xkeen.tar.gz)

Изменения с прошлой сборки: [`7a2fa74...3c385a0`](https://github.com/jameszeroX/XKeen/compare/7a2fa74b92ff509b1877f9f9840092f2d0313e50...3c385a03bd46f97a368e01ffcea65559a5bc58af).

###### Коммиты

- fix(installer): сохранять файлы при сбое обновления ([`3c385a0`](https://github.com/jameszeroX/XKeen/commit/3c385a03bd46f97a368e01ffcea65559a5bc58af)) — rangerxxyy

---

#### XKeen 2.2 Beta (время сборки: 2026-11-16 08:57:22 MSK)

Сборка из [`8c8bbf4`](https://github.com/jameszeroX/XKeen/commit/8c8bbf4fddab856099326ea7d11395365be5d82f).

Скачать: [xkeen.tar.gz](https://github.com/jameszeroX/XKeen/raw/7a2fa74b92ff509b1877f9f9840092f2d0313e50/test/xkeen.tar.gz)

Изменения с прошлой сборки: [`6f1cd3e...8c8bbf4`](https://github.com/jameszeroX/XKeen/compare/6f1cd3e8c91c4b053d2ab082245c5aa3724a2baa...8c8bbf4fddab856099326ea7d11395365be5d82f).

###### Коммиты

- fix(xray): находить transport по ключу JSON ([`8c8bbf4`](https://github.com/jameszeroX/XKeen/commit/8c8bbf4fddab856099326ea7d11395365be5d82f)) — rangerxxyy

---

#### XKeen 2.2 Beta (время сборки: 2026-11-16 08:35:05 MSK)

Сборка из [`b5987c0`](https://github.com/jameszeroX/XKeen/commit/b5987c0bec7225193fe809ce52434eba00f479f5).

Скачать: [xkeen.tar.gz](https://github.com/jameszeroX/XKeen/raw/6f1cd3e8c91c4b053d2ab082245c5aa3724a2baa/test/xkeen.tar.gz)

Изменения с прошлой сборки: [`866fb4e...b5987c0`](https://github.com/jameszeroX/XKeen/compare/866fb4e29ddb2d9f4b32a6a6f45db223cc9ede69...b5987c0bec7225193fe809ce52434eba00f479f5).

###### Коммиты

- fix(backup): проверять восстановление XKeen ([`b5987c0`](https://github.com/jameszeroX/XKeen/commit/b5987c0bec7225193fe809ce52434eba00f479f5)) — rangerxxyy

---

#### XKeen 2.2 Beta (время сборки: 2026-11-16 08:34:06 MSK)

Сборка из [`cce3173`](https://github.com/jameszeroX/XKeen/commit/cce317373d09c97509c9acae6de5e2ce68aea4d5).

Скачать: [xkeen.tar.gz](https://github.com/jameszeroX/XKeen/raw/866fb4e29ddb2d9f4b32a6a6f45db223cc9ede69/test/xkeen.tar.gz)

Изменения с прошлой сборки: [`7bda1c9...cce3173`](https://github.com/jameszeroX/XKeen/compare/7bda1c94c4afb1c360560ce35980960670f3f4d3...cce317373d09c97509c9acae6de5e2ce68aea4d5).

###### Коммиты

- fix(diagnostics): исправить маскирование и выбор PID ([`cce3173`](https://github.com/jameszeroX/XKeen/commit/cce317373d09c97509c9acae6de5e2ce68aea4d5)) — rangerxxyy

---

#### XKeen 2.2 Beta (время сборки: 2026-11-16 08:32:25 MSK)

Сборка из [`604706e`](https://github.com/jameszeroX/XKeen/commit/604706e3a20db7c484928a2266057dd5548ce312).

Скачать: [xkeen.tar.gz](https://github.com/jameszeroX/XKeen/raw/7bda1c94c4afb1c360560ce35980960670f3f4d3/test/xkeen.tar.gz)

Изменения с прошлой сборки: [`655bc15...604706e`](https://github.com/jameszeroX/XKeen/compare/655bc15ae402330ddfb4a0c85cd250f6dc8212d1...604706e3a20db7c484928a2266057dd5548ce312).

###### Коммиты

- fix(backup): сохранять конфигурацию при ошибке восстановления ([`604706e`](https://github.com/jameszeroX/XKeen/commit/604706e3a20db7c484928a2266057dd5548ce312)) — rangerxxyy

---

#### XKeen 2.2 Beta (время сборки: 2026-11-16 08:31:12 MSK)

Сборка из [`4562979`](https://github.com/jameszeroX/XKeen/commit/45629795a5a20d3ead40d50690c2a2eae4abc5e6).

Скачать: [xkeen.tar.gz](https://github.com/jameszeroX/XKeen/raw/655bc15ae402330ddfb4a0c85cd250f6dc8212d1/test/xkeen.tar.gz)

Изменения с прошлой сборки: [`bfc63f7...4562979`](https://github.com/jameszeroX/XKeen/compare/bfc63f775cd094ced5a1595b31bfc54537bb34a2...45629795a5a20d3ead40d50690c2a2eae4abc5e6).

###### Коммиты

- fix(geodata): проверять результат установки файлов ([`4562979`](https://github.com/jameszeroX/XKeen/commit/45629795a5a20d3ead40d50690c2a2eae4abc5e6)) — rangerxxyy

---

#### XKeen 2.2 Beta (время сборки: 2026-11-16 08:24:39 MSK)

Сборка из [`589b8f3`](https://github.com/jameszeroX/XKeen/commit/589b8f38db65fa8aca9a8e58566fe07c53689dd0).

Скачать: [xkeen.tar.gz](https://github.com/jameszeroX/XKeen/raw/bfc63f775cd094ced5a1595b31bfc54537bb34a2/test/xkeen.tar.gz)

Изменения с прошлой сборки: [`9e1b20a...589b8f3`](https://github.com/jameszeroX/XKeen/compare/9e1b20ab4a9caef46cd8b9f1d39067219f18003e...589b8f38db65fa8aca9a8e58566fe07c53689dd0).

###### Коммиты

- fix(cli): завершать меню при закрытом вводе ([`589b8f3`](https://github.com/jameszeroX/XKeen/commit/589b8f38db65fa8aca9a8e58566fe07c53689dd0)) — rangerxxyy

---

#### XKeen 2.2 Beta (время сборки: 2026-11-12 09:00:32 MSK)

Сборка из [`4ff938e`](https://github.com/jameszeroX/XKeen/commit/4ff938e699c8c6941b17d1404f09c11b54e3c152).

Скачать: [xkeen.tar.gz](https://github.com/jameszeroX/XKeen/raw/9e1b20ab4a9caef46cd8b9f1d39067219f18003e/test/xkeen.tar.gz)

Изменения с прошлой сборки: [`4309e3f...4ff938e`](https://github.com/jameszeroX/XKeen/compare/4309e3f9a0b84d365696ca82e736cff7182e48c4...4ff938e699c8c6941b17d1404f09c11b54e3c152).

###### Коммиты

- Auto-create RCI token on KeeneticOS 5.2+ ([`4ff938e`](https://github.com/jameszeroX/XKeen/commit/4ff938e699c8c6941b17d1404f09c11b54e3c152)) — jameszeroX

---

#### XKeen 2.2 Beta (время сборки: 2026-11-10 08:45:04 MSK)

Сборка из [`b8646bd`](https://github.com/jameszeroX/XKeen/commit/b8646bdb886471f9d3b1b97e9562e912c618c0af).

Скачать: [xkeen.tar.gz](https://github.com/jameszeroX/XKeen/raw/4309e3f9a0b84d365696ca82e736cff7182e48c4/test/xkeen.tar.gz)

Изменения с прошлой сборки: [`b1551c0...b8646bd`](https://github.com/jameszeroX/XKeen/compare/b1551c0b39395cf0729d1b9d9d35b6c0df27c553...b8646bdb886471f9d3b1b97e9562e912c618c0af).

###### Коммиты

- fix: исправлен многострочный прогресс-бар загрузки в curl 8.23+ ([`b8646bd`](https://github.com/jameszeroX/XKeen/commit/b8646bdb886471f9d3b1b97e9562e912c618c0af)) — jameszeroX

---

#### XKeen 2.2 Beta (время сборки: 2026-11-09 15:05:46 MSK)

Сборка из [`d2c86c9`](https://github.com/jameszeroX/XKeen/commit/d2c86c9153724aa5dcea2426aafc179e06c81a4b).

Скачать: [xkeen.tar.gz](https://github.com/jameszeroX/XKeen/raw/b1551c0b39395cf0729d1b9d9d35b6c0df27c553/test/xkeen.tar.gz)

Изменения с прошлой сборки: [`79956e0...d2c86c9`](https://github.com/jameszeroX/XKeen/compare/79956e081256ab8e96876b3fb584e217a1e74774...d2c86c9153724aa5dcea2426aafc179e06c81a4b).

###### Коммиты

- Use numeric UID for rundir ownership check #266 ([`d2c86c9`](https://github.com/jameszeroX/XKeen/commit/d2c86c9153724aa5dcea2426aafc179e06c81a4b)) — jameszeroX

---

#### XKeen 2.2 Beta (время сборки: 2026-11-06 08:02:45 MSK)

Сборка из [`2647b1f`](https://github.com/jameszeroX/XKeen/commit/2647b1f6de7dfce5b923d73c8b6e1562c707b8dd).

Скачать: [xkeen.tar.gz](https://github.com/jameszeroX/XKeen/raw/79956e081256ab8e96876b3fb584e217a1e74774/test/xkeen.tar.gz)

Изменения с прошлой сборки: [`dae6063...2647b1f`](https://github.com/jameszeroX/XKeen/compare/dae606324f67215879665cc6e5c41b7e404fcf28...2647b1f6de7dfce5b923d73c8b6e1562c707b8dd).

###### Коммиты

- Bump to 2.2 Beta and fix IPv6 subnet reset ([`2647b1f`](https://github.com/jameszeroX/XKeen/commit/2647b1f6de7dfce5b923d73c8b6e1562c707b8dd)) — jameszeroX

---

#### XKeen 2.1.1 Beta (время сборки: 2026-11-05 07:50:11 MSK)

Сборка из [`662aea3`](https://github.com/jameszeroX/XKeen/commit/662aea3785e862c5c88866f8bab8590bab983c43).

Скачать: [xkeen.tar.gz](https://github.com/jameszeroX/XKeen/raw/dae606324f67215879665cc6e5c41b7e404fcf28/test/xkeen.tar.gz)

Изменения с прошлой сборки: [`4e8d66c...662aea3`](https://github.com/jameszeroX/XKeen/compare/4e8d66c98594432f76f2b9e1d29523d5310cf6ac...662aea3785e862c5c88866f8bab8590bab983c43).

###### Коммиты

- В проверку исправности пакетов Entware добавлена утилита ip-full и её переустановка в случае необходимости ([`662aea3`](https://github.com/jameszeroX/XKeen/commit/662aea3785e862c5c88866f8bab8590bab983c43)) — jameszeroX

---

#### XKeen 2.1.1 Beta (время сборки: 2026-11-04 11:14:08 MSK)

Сборка из [`3b1b422`](https://github.com/jameszeroX/XKeen/commit/3b1b422c6810ea942db8ac525bb60f682e7de499).

Скачать: [xkeen.tar.gz](https://github.com/jameszeroX/XKeen/raw/4e8d66c98594432f76f2b9e1d29523d5310cf6ac/test/xkeen.tar.gz)

Изменения с прошлой сборки: [`527136a...3b1b422`](https://github.com/jameszeroX/XKeen/compare/527136a93d5acd64ddc0545329fe7a3662cbecc3...3b1b422c6810ea942db8ac525bb60f682e7de499).

###### Коммиты

- Adjustment of the requirement for free-space ([`3b1b422`](https://github.com/jameszeroX/XKeen/commit/3b1b422c6810ea942db8ac525bb60f682e7de499)) — jameszeroX

---

#### XKeen 2.1.1 Beta (время сборки: 2026-11-03 17:32:31 MSK)

Сборка из [`56e54aa`](https://github.com/jameszeroX/XKeen/commit/56e54aa5e9055d7f626bdb09c128a688262bb293).

Скачать: [xkeen.tar.gz](https://github.com/jameszeroX/XKeen/raw/527136a93d5acd64ddc0545329fe7a3662cbecc3/test/xkeen.tar.gz)

Изменения с прошлой сборки: [`58c0d65...56e54aa`](https://github.com/jameszeroX/XKeen/compare/58c0d65aac8617f9721a9c46b0605cde2a4b6d19...56e54aa5e9055d7f626bdb09c128a688262bb293).

###### Коммиты

- Update Info ([`56e54aa`](https://github.com/jameszeroX/XKeen/commit/56e54aa5e9055d7f626bdb09c128a688262bb293)) — jameszeroX

---

#### XKeen 2.1.1 Beta (время сборки: 2026-11-03 07:52:35 MSK)

Сборка из [`9359409`](https://github.com/jameszeroX/XKeen/commit/93594092c8e2dd4225b18582f37f15c277b425ee).

Скачать: [xkeen.tar.gz](https://github.com/jameszeroX/XKeen/raw/58c0d65aac8617f9721a9c46b0605cde2a4b6d19/test/xkeen.tar.gz)

Изменения с прошлой сборки: [`d2a9ab8...9359409`](https://github.com/jameszeroX/XKeen/compare/d2a9ab8b9c853f1f7b8cde60cb6ea96042bfd752...93594092c8e2dd4225b18582f37f15c277b425ee).

###### Коммиты

- Feat: пользовательские имена встроенных политик xkeen и xkeen_full #263 ([`8e2e2c2`](https://github.com/jameszeroX/XKeen/commit/8e2e2c223706a00e4a2d130ab6d7b5a570a96cdc)) — jameszeroX

---

#### XKeen 2.1.1 Beta (время сборки: 2026-11-02 10:15:43 MSK)

Сборка из [`6b26912`](https://github.com/jameszeroX/XKeen/commit/6b26912e349c319283f6e5ae3eb89ba5107f17d6).

Скачать: [xkeen.tar.gz](https://github.com/jameszeroX/XKeen/raw/d2a9ab8b9c853f1f7b8cde60cb6ea96042bfd752/test/xkeen.tar.gz)

Изменения с прошлой сборки: [`78a9b4a...6b26912`](https://github.com/jameszeroX/XKeen/compare/78a9b4a061d28fabd82d50e0ef93cbee6d1edc51...6b26912e349c319283f6e5ae3eb89ba5107f17d6).

###### Коммиты

- Fix: порты проксирования и порты исключения теперь учитываются при проксировании Entware #262 ([`6b26912`](https://github.com/jameszeroX/XKeen/commit/6b26912e349c319283f6e5ae3eb89ba5107f17d6)) — jameszeroX

---

#### XKeen 2.1.1 Beta (время сборки: 2026-11-01 15:31:42 MSK)

Сборка из [`fa62191`](https://github.com/jameszeroX/XKeen/commit/fa62191d259daf16c1fbf4224cf3b387e246d8b3).

Скачать: [xkeen.tar.gz](https://github.com/jameszeroX/XKeen/raw/78a9b4a061d28fabd82d50e0ef93cbee6d1edc51/test/xkeen.tar.gz)

Изменения с прошлой сборки: [`985bd74...fa62191`](https://github.com/jameszeroX/XKeen/compare/985bd74a168b4b820b14188fdb75174fac4be9d7...fa62191d259daf16c1fbf4224cf3b387e246d8b3).

###### Коммиты

- Fix Entware package detection and repair #260 ([`fa62191`](https://github.com/jameszeroX/XKeen/commit/fa62191d259daf16c1fbf4224cf3b387e246d8b3)) — jameszeroX

---

#### XKeen 2.1.1 Beta (время сборки: 2026-11-01 12:39:52 MSK)

Сборка из [`03c5f3b`](https://github.com/jameszeroX/XKeen/commit/03c5f3bdac295a472c37e3d3e883da39f0bb9d14).

Скачать: [xkeen.tar.gz](https://github.com/jameszeroX/XKeen/raw/985bd74a168b4b820b14188fdb75174fac4be9d7/test/xkeen.tar.gz)

Изменения с прошлой сборки: [`1898c4b...03c5f3b`](https://github.com/jameszeroX/XKeen/compare/1898c4b0628415597e0be2a6fb27579f162f1041...03c5f3bdac295a472c37e3d3e883da39f0bb9d14).

###### Коммиты

- feat: удержание killswitch на время xkeen -restart ([`03c5f3b`](https://github.com/jameszeroX/XKeen/commit/03c5f3bdac295a472c37e3d3e883da39f0bb9d14)) — jameszeroX

---

#### XKeen 2.1.1 Beta (время сборки: 2026-10-31 11:23:16 MSK)

Сборка из [`d578a10`](https://github.com/jameszeroX/XKeen/commit/d578a1022064a6c636535170117a8d2bb19551d0).

Скачать: [xkeen.tar.gz](https://github.com/jameszeroX/XKeen/raw/1898c4b0628415597e0be2a6fb27579f162f1041/test/xkeen.tar.gz)

Изменения с прошлой сборки: [`1fd39e6...d578a10`](https://github.com/jameszeroX/XKeen/compare/1fd39e66958fd48fb41a9f3774646e345fa5af96...d578a1022064a6c636535170117a8d2bb19551d0).

###### Коммиты

- fix: recognize implicit Xray run invocations ([`d578a10`](https://github.com/jameszeroX/XKeen/commit/d578a1022064a6c636535170117a8d2bb19551d0)) — Vladislav Tupikin

---

#### XKeen 2.1.1 Beta (время сборки: 2026-10-31 11:16:28 MSK)

Сборка из [`d621437`](https://github.com/jameszeroX/XKeen/commit/d621437172e33f2aededf05c9308cdd00c74534b).

Скачать: [xkeen.tar.gz](https://github.com/jameszeroX/XKeen/raw/1fd39e66958fd48fb41a9f3774646e345fa5af96/test/xkeen.tar.gz)

Изменения с прошлой сборки: [`864ee08...d621437`](https://github.com/jameszeroX/XKeen/compare/864ee08b161224525e91407987a6681fbad3e4cb...d621437172e33f2aededf05c9308cdd00c74534b).

###### Коммиты

- Update about.sh ([`d621437`](https://github.com/jameszeroX/XKeen/commit/d621437172e33f2aededf05c9308cdd00c74534b)) — jameszeroX

---

#### XKeen 2.1.1 Beta (время сборки: 2026-10-30 18:22:18 MSK)

Сборка из [`84d37ab`](https://github.com/jameszeroX/XKeen/commit/84d37abfc08f4cf872c2b2fd068c43c0f94da1ec).

Скачать: [xkeen.tar.gz](https://github.com/jameszeroX/XKeen/raw/864ee08b161224525e91407987a6681fbad3e4cb/test/xkeen.tar.gz)

Изменения с прошлой сборки: [`03b2dc1...84d37ab`](https://github.com/jameszeroX/XKeen/compare/03b2dc19660342860fc63a39e01083699e53dc3a...84d37abfc08f4cf872c2b2fd068c43c0f94da1ec).

###### Коммиты

- Fix IPv6 Default subnet handling ([`84d37ab`](https://github.com/jameszeroX/XKeen/commit/84d37abfc08f4cf872c2b2fd068c43c0f94da1ec)) — jameszeroX

---

#### XKeen 2.1.1 Beta (время сборки: 2026-10-29 18:21:57 MSK)

Сборка из [`fe9f5e9`](https://github.com/jameszeroX/XKeen/commit/fe9f5e9be59311cf0eda0bd3e5b2453f631a48b2).

Скачать: [xkeen.tar.gz](https://github.com/jameszeroX/XKeen/raw/03b2dc19660342860fc63a39e01083699e53dc3a/test/xkeen.tar.gz)

Изменения с прошлой сборки: [`15f3c27...fe9f5e9`](https://github.com/jameszeroX/XKeen/compare/15f3c276184bf92852af487dcaa1c15c141be067...fe9f5e9be59311cf0eda0bd3e5b2453f631a48b2).

###### Коммиты

- Fix kill-switch and proxy crash handling ([`fe9f5e9`](https://github.com/jameszeroX/XKeen/commit/fe9f5e9be59311cf0eda0bd3e5b2453f631a48b2)) — jameszeroX

---

#### XKeen 2.1.1 Beta (время сборки: 2026-10-28 09:33:36 MSK)

Сборка из [`b97d963`](https://github.com/jameszeroX/XKeen/commit/b97d963ea9472d2430d8f05fb5f5990f3d2f4ffd).

Скачать: [xkeen.tar.gz](https://github.com/jameszeroX/XKeen/raw/15f3c276184bf92852af487dcaa1c15c141be067/test/xkeen.tar.gz)

Изменения с прошлой сборки: [`ae6b4e8...b97d963`](https://github.com/jameszeroX/XKeen/compare/ae6b4e8be35d4da08a869b88023fc411f0a5cc96...b97d963ea9472d2430d8f05fb5f5990f3d2f4ffd).

###### Коммиты

- Add manual balancer node selection and pinning ([`b97d963`](https://github.com/jameszeroX/XKeen/commit/b97d963ea9472d2430d8f05fb5f5990f3d2f4ffd)) — jameszeroX

---

#### XKeen 2.1.1 Beta (время сборки: 2026-10-28 08:11:45 MSK)

Сборка из [`ba31718`](https://github.com/jameszeroX/XKeen/commit/ba31718bca462c17979e73662ee40391989d0ac1).

Скачать: [xkeen.tar.gz](https://github.com/jameszeroX/XKeen/raw/ae6b4e8be35d4da08a869b88023fc411f0a5cc96/test/xkeen.tar.gz)

Изменения с прошлой сборки: [`4accbf9...ba31718`](https://github.com/jameszeroX/XKeen/compare/4accbf9d59d32ca73b4b8e193de38181e5887b29...ba31718bca462c17979e73662ee40391989d0ac1).

###### Коммиты

- fix: redact complete credentials in diagnostic reports ([`92f2383`](https://github.com/jameszeroX/XKeen/commit/92f23838c5482d1ea5e507fb74022586111703f5)) — Vladislav Tupikin
- Refactor sensitive data masking functions in script ([`695a0b0`](https://github.com/jameszeroX/XKeen/commit/695a0b00be33648c42ff0c8807f9416d9423255b)) — jameszeroX
- Refactor sensitive data masking functions in script ([`41822cc`](https://github.com/jameszeroX/XKeen/commit/41822cc6d5f7b6bbf75339742f38e497dc55f471)) — jameszeroX
- Update 03_tools_diagnostic.sh ([`dd57f20`](https://github.com/jameszeroX/XKeen/commit/dd57f2085b1a427dcabc4ec47c9b730e2ff75a55)) — jameszeroX
- Update diagnostic script to use xkeen_config file ([`47d7dd7`](https://github.com/jameszeroX/XKeen/commit/47d7dd702662b0e25bccb507cc6a986513f4278d)) — jameszeroX
- fix: publish complete backups and guard installation swaps ([`9ec8d7b`](https://github.com/jameszeroX/XKeen/commit/9ec8d7bf6c34135ed02e827cce80597abfb3e7ea)) — Vladislav Tupikin
- fix: distinguish proxy daemons and refresh firewall state ([`eb63b89`](https://github.com/jameszeroX/XKeen/commit/eb63b89c975235a00b81550f8538f5d49a149dde)) — Vladislav Tupikin
- fix: isolate concurrent deny MAC refresh sets ([`d767399`](https://github.com/jameszeroX/XKeen/commit/d7673994213640347c2c1d1b095fd1918bac6131)) — Vladislav Tupikin
- fix: handle CLI EOF and preserve chained options ([`f7a2eb7`](https://github.com/jameszeroX/XKeen/commit/f7a2eb7a2fcba15a66451ca824d9a1665a2bfa34)) — Vladislav Tupikin
- fix: preserve speed balancer configuration and error state ([`5050ecf`](https://github.com/jameszeroX/XKeen/commit/5050ecfb427358fad9a8f6fbb2d968755d69e498)) — Vladislav Tupikin
- fix: restore Xray after speed balancer setup failures ([`6031fc1`](https://github.com/jameszeroX/XKeen/commit/6031fc161bc51685bf0250baaf1601e12e5ddc7b)) — Vladislav Tupikin
- fix: propagate speed balancer tick failures ([`ba31718`](https://github.com/jameszeroX/XKeen/commit/ba31718bca462c17979e73662ee40391989d0ac1)) — Vladislav Tupikin

---

#### XKeen 2.1.1 Beta (время сборки: 2026-10-23 08:42:47 MSK)

Сборка из [`f3a7fe2`](https://github.com/jameszeroX/XKeen/commit/f3a7fe23694469eee3323c6deccda9d99d6a7b89).

Скачать: [xkeen.tar.gz](https://github.com/jameszeroX/XKeen/raw/4accbf9d59d32ca73b4b8e193de38181e5887b29/test/xkeen.tar.gz)

Изменения с прошлой сборки: [`0f3da4b...f3a7fe2`](https://github.com/jameszeroX/XKeen/compare/0f3da4ba8e98a4628bcdeac48469260f07a3eb49...f3a7fe23694469eee3323c6deccda9d99d6a7b89).

###### Коммиты

- Add support for the xkeen_full policy to the PBR ([`f3a7fe2`](https://github.com/jameszeroX/XKeen/commit/f3a7fe23694469eee3323c6deccda9d99d6a7b89)) — jameszeroX

---

#### XKeen 2.1.1 Beta (время сборки: 2026-10-22 10:57:30 MSK)

Сборка из [`f723b66`](https://github.com/jameszeroX/XKeen/commit/f723b66d34a0397b7affc6ab1516e399d7604e47).

Скачать: [xkeen.tar.gz](https://github.com/jameszeroX/XKeen/raw/0f3da4ba8e98a4628bcdeac48469260f07a3eb49/test/xkeen.tar.gz)

Изменения с прошлой сборки: [`3dfe74f...f723b66`](https://github.com/jameszeroX/XKeen/compare/3dfe74fb30fe6edfd5170f6df054621862f2341f...f723b66d34a0397b7affc6ab1516e399d7604e47).

###### Коммиты

- Handle JSON comments in xkeen.json config  for -pbr function ([`f723b66`](https://github.com/jameszeroX/XKeen/commit/f723b66d34a0397b7affc6ab1516e399d7604e47)) — jameszeroX

---

#### XKeen 2.1.1 Beta (время сборки: 2026-10-21 08:33:33 MSK)

Сборка из [`f06f084`](https://github.com/jameszeroX/XKeen/commit/f06f08422c995adcce480ffdb08593aed228a339).

Скачать: [xkeen.tar.gz](https://github.com/jameszeroX/XKeen/raw/3dfe74fb30fe6edfd5170f6df054621862f2341f/test/xkeen.tar.gz)

Изменения с прошлой сборки: [`834c79f...f06f084`](https://github.com/jameszeroX/XKeen/compare/834c79fe22fdc0000b1347b4ae8015c0c16bd856...f06f08422c995adcce480ffdb08593aed228a339).

###### Коммиты

- Simplify WAN IP detection logic ([`f06f084`](https://github.com/jameszeroX/XKeen/commit/f06f08422c995adcce480ffdb08593aed228a339)) — jameszeroX

---

#### XKeen 2.1.1 Beta (время сборки: 2026-10-20 10:22:02 MSK)

Сборка из [`5c3c584`](https://github.com/jameszeroX/XKeen/commit/5c3c584a5c2b74a50fbe6a258e74c09af2971607).

Скачать: [xkeen.tar.gz](https://github.com/jameszeroX/XKeen/raw/834c79fe22fdc0000b1347b4ae8015c0c16bd856/test/xkeen.tar.gz)

Изменения с прошлой сборки: [`9c5e66d...5c3c584`](https://github.com/jameszeroX/XKeen/compare/9c5e66de15439690414e51d88bbbc0ce85c1fa04...5c3c584a5c2b74a50fbe6a258e74c09af2971607).

###### Коммиты

- Skip RCI token probe for -stop/-status commands ([`5c3c584`](https://github.com/jameszeroX/XKeen/commit/5c3c584a5c2b74a50fbe6a258e74c09af2971607)) — jameszeroX

---

#### XKeen 2.1.1 Beta (время сборки: 2026-10-20 09:39:58 MSK)

Сборка из [`fdf3788`](https://github.com/jameszeroX/XKeen/commit/fdf3788d724c9b04c34374066d07cd37ddca970b).

Скачать: [xkeen.tar.gz](https://github.com/jameszeroX/XKeen/raw/9c5e66de15439690414e51d88bbbc0ce85c1fa04/test/xkeen.tar.gz)

Изменения с прошлой сборки: [`bf84091...fdf3788`](https://github.com/jameszeroX/XKeen/compare/bf840911a2778d736ab06d19d50ef7c905480270...fdf3788d724c9b04c34374066d07cd37ddca970b).

###### Коммиты

- fix(init): don't wait for RCI in boot-time start ([`fdf3788`](https://github.com/jameszeroX/XKeen/commit/fdf3788d724c9b04c34374066d07cd37ddca970b)) — jameszeroX

---

#### XKeen 2.1.1 Beta (время сборки: 2026-10-20 09:23:37 MSK)

Сборка из [`ce8500b`](https://github.com/jameszeroX/XKeen/commit/ce8500b7fbec7497bff6c73bc9ff5248da1ba7e9).

Скачать: [xkeen.tar.gz](https://github.com/jameszeroX/XKeen/raw/bf840911a2778d736ab06d19d50ef7c905480270/test/xkeen.tar.gz)

Изменения с прошлой сборки: [`c7fe3e9...ce8500b`](https://github.com/jameszeroX/XKeen/compare/c7fe3e99d7f9469c85d0963e1da1a9a9d94bde5c...ce8500b7fbec7497bff6c73bc9ff5248da1ba7e9).

###### Коммиты

- Handle unmatched exclusions in iptables rules #252 ([`ce8500b`](https://github.com/jameszeroX/XKeen/commit/ce8500b7fbec7497bff6c73bc9ff5248da1ba7e9)) — jameszeroX

---

#### XKeen 2.1.1 Beta (время сборки: 2026-10-19 08:10:57 MSK)

Сборка из [`3db1931`](https://github.com/jameszeroX/XKeen/commit/3db193193b57986dfa60f3a5865789932c3b58f5).

Скачать: [xkeen.tar.gz](https://github.com/jameszeroX/XKeen/raw/c7fe3e99d7f9469c85d0963e1da1a9a9d94bde5c/test/xkeen.tar.gz)

Изменения с прошлой сборки: [`1bd3e59...3db1931`](https://github.com/jameszeroX/XKeen/compare/1bd3e598459f1176076a5897c17dce80df2b4f79...3db193193b57986dfa60f3a5865789932c3b58f5).

###### Коммиты

- Refactor divert chain check and add diagnostics ([`3db1931`](https://github.com/jameszeroX/XKeen/commit/3db193193b57986dfa60f3a5865789932c3b58f5)) — jameszeroX

---

#### XKeen 2.1.1 Beta (время сборки: 2026-10-18 11:56:38 MSK)

Сборка из [`c9e1401`](https://github.com/jameszeroX/XKeen/commit/c9e1401da7fa07e03e03aeb332c42cac0a35b954).

Скачать: [xkeen.tar.gz](https://github.com/jameszeroX/XKeen/raw/1bd3e598459f1176076a5897c17dce80df2b4f79/test/xkeen.tar.gz)

Изменения с прошлой сборки: [`6ba9c14...c9e1401`](https://github.com/jameszeroX/XKeen/compare/6ba9c142e779c8b70759156b31e54b02d1656972...c9e1401da7fa07e03e03aeb332c42cac0a35b954).

###### Коммиты

- feat(netfilter): add divert chain for tproxy mode ([`c9e1401`](https://github.com/jameszeroX/XKeen/commit/c9e1401da7fa07e03e03aeb332c42cac0a35b954)) — zxc-rv

---

#### XKeen 2.1.1 Beta (время сборки: 2026-10-17 11:33:29 MSK)

Сборка из [`6bb8b67`](https://github.com/jameszeroX/XKeen/commit/6bb8b67aecd9a4ab89d74f9def159eb2953d8dd8).

Скачать: [xkeen.tar.gz](https://github.com/jameszeroX/XKeen/raw/6ba9c142e779c8b70759156b31e54b02d1656972/test/xkeen.tar.gz)

Изменения с прошлой сборки: [`798d55f...6bb8b67`](https://github.com/jameszeroX/XKeen/compare/798d55ff58f7bf44c3f33574e605cbc9a1aed9ec...6bb8b67aecd9a4ab89d74f9def159eb2953d8dd8).

###### Коммиты

- fix(speed_balancer): теги с пробелами и selector по префиксу ([`6bb8b67`](https://github.com/jameszeroX/XKeen/commit/6bb8b67aecd9a4ab89d74f9def159eb2953d8dd8)) — jameszeroX

---

#### XKeen 2.1.1 Beta (время сборки: 2026-10-17 10:54:42 MSK)

Сборка из [`b935dc3`](https://github.com/jameszeroX/XKeen/commit/b935dc3ee88d77f7296e27739b2b73394902e61a).

Скачать: [xkeen.tar.gz](https://github.com/jameszeroX/XKeen/raw/798d55ff58f7bf44c3f33574e605cbc9a1aed9ec/test/xkeen.tar.gz)

Изменения с прошлой сборки: [`8dfbf9f...b935dc3`](https://github.com/jameszeroX/XKeen/compare/8dfbf9f77155e8df793a7e833c306a74b56c40a2...b935dc3ee88d77f7296e27739b2b73394902e61a).

###### Коммиты

- fix(speed_balancer): поддержка тегов outbound с пробелами в имени ([`b935dc3`](https://github.com/jameszeroX/XKeen/commit/b935dc3ee88d77f7296e27739b2b73394902e61a)) — jameszeroX

---

#### XKeen 2.1.1 Beta (время сборки: 2026-10-14 12:50:39 MSK)

Сборка из [`fe06896`](https://github.com/jameszeroX/XKeen/commit/fe068964c2d470b15dcd3e6a3be8c7f47e5d37a5).

Скачать: [xkeen.tar.gz](https://github.com/jameszeroX/XKeen/raw/8dfbf9f77155e8df793a7e833c306a74b56c40a2/test/xkeen.tar.gz)

Изменения с прошлой сборки: [`47ece51...fe06896`](https://github.com/jameszeroX/XKeen/compare/47ece51b3e0214b948205b92ed6e074ab5a14f0e...fe068964c2d470b15dcd3e6a3be8c7f47e5d37a5).

###### Коммиты

- Fix proxy warnings and cache reset ([`fe06896`](https://github.com/jameszeroX/XKeen/commit/fe068964c2d470b15dcd3e6a3be8c7f47e5d37a5)) — jameszeroX

---

#### XKeen 2.1.1 Beta (время сборки: 2026-10-13 21:20:44 MSK)

Сборка из [`3d26ae0`](https://github.com/jameszeroX/XKeen/commit/3d26ae06339dea10e38565226b4239828292c5cf).

Скачать: [xkeen.tar.gz](https://github.com/jameszeroX/XKeen/raw/47ece51b3e0214b948205b92ed6e074ab5a14f0e/test/xkeen.tar.gz)

Изменения с прошлой сборки: [`3fa0ca1...3d26ae0`](https://github.com/jameszeroX/XKeen/compare/3fa0ca1bb43765c5ec0e317bd85174f5b1336052...3d26ae06339dea10e38565226b4239828292c5cf).

###### Коммиты

- Clarify install readiness and docs ([`3d26ae0`](https://github.com/jameszeroX/XKeen/commit/3d26ae06339dea10e38565226b4239828292c5cf)) — jameszeroX

---

#### XKeen 2.1.1 Beta (время сборки: 2026-10-13 09:26:38 MSK)

Сборка из [`337be7e`](https://github.com/jameszeroX/XKeen/commit/337be7e9644bb8335f2d1880cdb89d4c25fbf1d3).

Скачать: [xkeen.tar.gz](https://github.com/jameszeroX/XKeen/raw/3fa0ca1bb43765c5ec0e317bd85174f5b1336052/test/xkeen.tar.gz)

Изменения с прошлой сборки: [`93227cf...337be7e`](https://github.com/jameszeroX/XKeen/compare/93227cf3b35c7886ca7d63c13b143e8580b3bfbc...337be7e9644bb8335f2d1880cdb89d4c25fbf1d3).

###### Коммиты

- fix: распаковка xkeen.tar.gz целиком вместо выборки по именам ([`337be7e`](https://github.com/jameszeroX/XKeen/commit/337be7e9644bb8335f2d1880cdb89d4c25fbf1d3)) — Dmitry Avdonkin

---

#### XKeen 2.1.1 Beta (время сборки: 2026-10-11 12:11:43 MSK)

Сборка из [`d5cab1f`](https://github.com/jameszeroX/XKeen/commit/d5cab1fcd49c9cb0969491329dbf0da4586809dc).

Скачать: [xkeen.tar.gz](https://github.com/jameszeroX/XKeen/raw/93227cf3b35c7886ca7d63c13b143e8580b3bfbc/test/xkeen.tar.gz)

Изменения с прошлой сборки: [`ae68a69...d5cab1f`](https://github.com/jameszeroX/XKeen/compare/ae68a694b58c44bba315cf8daa3ca8ddf2e99f8c...d5cab1fcd49c9cb0969491329dbf0da4586809dc).

###### Коммиты

- Refactor RCI access ([`d5cab1f`](https://github.com/jameszeroX/XKeen/commit/d5cab1fcd49c9cb0969491329dbf0da4586809dc)) — jameszeroX

---

#### XKeen 2.1.1 Beta (время сборки: 2026-10-06 11:10:33 MSK)

Сборка из [`b28c37e`](https://github.com/jameszeroX/XKeen/commit/b28c37e63bd1dd56759dc245be1d8feb03b3d453).

Скачать: [xkeen.tar.gz](https://github.com/jameszeroX/XKeen/raw/ae68a694b58c44bba315cf8daa3ca8ddf2e99f8c/test/xkeen.tar.gz)

Изменения с прошлой сборки: [`8cbd1bf...b28c37e`](https://github.com/jameszeroX/XKeen/compare/8cbd1bfe6a393175aeec360d78f0c90676253c3a...b28c37e63bd1dd56759dc245be1d8feb03b3d453).

###### Коммиты

- Bump version to 2.1.1 Beta ([`b6b21f4`](https://github.com/jameszeroX/XKeen/commit/b6b21f487d707571c92a4a920a25ee8b5e9793c5)) — jameszeroX

---

#### XKeen 2.1 Stable (время сборки: 2026-10-06 10:56:20 MSK)

Сборка из [`adb1706`](https://github.com/jameszeroX/XKeen/commit/adb1706e62d472329bd8824db00144f21a9571a0).

Скачать: [xkeen.tar.gz](https://github.com/jameszeroX/XKeen/raw/8cbd1bfe6a393175aeec360d78f0c90676253c3a/test/xkeen.tar.gz)

Изменения с прошлой сборки: [`e7e1f26...adb1706`](https://github.com/jameszeroX/XKeen/compare/e7e1f26d1246d40d80d9e001d2af4d8100bcaf2f...adb1706e62d472329bd8824db00144f21a9571a0).

###### Коммиты

- XKeen 2.1 Release ([`adb1706`](https://github.com/jameszeroX/XKeen/commit/adb1706e62d472329bd8824db00144f21a9571a0)) — jameszeroX

---

#### XKeen 2.0.1 Beta (время сборки: 2026-10-05 11:44:46 MSK)

Сборка из [`7b9435d`](https://github.com/jameszeroX/XKeen/commit/7b9435d8a98489c3ed21141138be20453ab2106c).

Скачать: [xkeen.tar.gz](https://github.com/jameszeroX/XKeen/raw/e7e1f26d1246d40d80d9e001d2af4d8100bcaf2f/test/xkeen.tar.gz)

Изменения с прошлой сборки: [`c09242d...7b9435d`](https://github.com/jameszeroX/XKeen/compare/c09242d304c279b6edf572499840976885d2b9cb...7b9435d8a98489c3ed21141138be20453ab2106c).

###### Коммиты

- Minor UI fix ([`7b9435d`](https://github.com/jameszeroX/XKeen/commit/7b9435d8a98489c3ed21141138be20453ab2106c)) — jameszeroX

---

#### XKeen 2.0.1 Beta (время сборки: 2026-10-05 11:02:04 MSK)

Сборка из [`ef2b258`](https://github.com/jameszeroX/XKeen/commit/ef2b258652e49b401258f82f97f3cd3664b24dd9).

Скачать: [xkeen.tar.gz](https://github.com/jameszeroX/XKeen/raw/c09242d304c279b6edf572499840976885d2b9cb/test/xkeen.tar.gz)

Изменения с прошлой сборки: [`3f44f2a...ef2b258`](https://github.com/jameszeroX/XKeen/compare/3f44f2a25ec65808d9b135d0dc5a274a3afaf796...ef2b258652e49b401258f82f97f3cd3664b24dd9).

###### Коммиты

- Add auto mode for xkeen -uk update ([`ef2b258`](https://github.com/jameszeroX/XKeen/commit/ef2b258652e49b401258f82f97f3cd3664b24dd9)) — jameszeroX

---

#### XKeen 2.0.1 Beta (время сборки: 2026-10-02 12:10:42 MSK)

Сборка из [`6edce01`](https://github.com/jameszeroX/XKeen/commit/6edce0140e67cf2e01f446fa5b029ad64d689680).

Скачать: [xkeen.tar.gz](https://github.com/jameszeroX/XKeen/raw/3f44f2a25ec65808d9b135d0dc5a274a3afaf796/test/xkeen.tar.gz)

Изменения с прошлой сборки: [`a70b721...6edce01`](https://github.com/jameszeroX/XKeen/compare/a70b721b5b6c589d3c323a314988bad8adfd9b9e...6edce0140e67cf2e01f446fa5b029ad64d689680).

###### Коммиты

- feat: Add non-interactive autoinstall mode to XKeen ([`6edce01`](https://github.com/jameszeroX/XKeen/commit/6edce0140e67cf2e01f446fa5b029ad64d689680)) — jameszeroX

---

#### XKeen 2.0.1 Beta (время сборки: 2026-09-30 14:51:40 MSK)

Сборка из [`405224e`](https://github.com/jameszeroX/XKeen/commit/405224e10ca33c74b33540b0efef01db22ff8e04).

Скачать: [xkeen.tar.gz](https://github.com/jameszeroX/XKeen/raw/a70b721b5b6c589d3c323a314988bad8adfd9b9e/test/xkeen.tar.gz)

Изменения с прошлой сборки: [`147f986...405224e`](https://github.com/jameszeroX/XKeen/compare/147f98663f68750ac0521272489b1cc437e9dfab...405224e10ca33c74b33540b0efef01db22ff8e04).

###### Коммиты

- Restrict release tags to version-like tags ([`405224e`](https://github.com/jameszeroX/XKeen/commit/405224e10ca33c74b33540b0efef01db22ff8e04)) — jameszeroX

---

#### XKeen 2.0.1 Beta (время сборки: 2026-09-29 12:48:55 MSK)

Сборка из [`9b5e7c8`](https://github.com/jameszeroX/XKeen/commit/9b5e7c839df66f1ac9ca5512314bf8f63d4bfd0e).

Скачать: [xkeen.tar.gz](https://github.com/jameszeroX/XKeen/raw/147f98663f68750ac0521272489b1cc437e9dfab/test/xkeen.tar.gz)

Изменения с прошлой сборки: [`72bb57f...9b5e7c8`](https://github.com/jameszeroX/XKeen/compare/72bb57faafddf2df6db8e80186cd57e4659f2b6f...9b5e7c839df66f1ac9ca5512314bf8f63d4bfd0e).

###### Коммиты

- fix(hook): сброс UDP-conntrack клиентов после пересборки правил ([`9b5e7c8`](https://github.com/jameszeroX/XKeen/commit/9b5e7c839df66f1ac9ca5512314bf8f63d4bfd0e)) — jameszeroX

---

#### XKeen 2.0.1 Beta (время сборки: 2026-09-25 14:35:05 MSK)

Сборка из [`6fbfddc`](https://github.com/jameszeroX/XKeen/commit/6fbfddc47c186160fd05614bb78c3f31f3dff343).

Скачать: [xkeen.tar.gz](https://github.com/jameszeroX/XKeen/raw/72bb57faafddf2df6db8e80186cd57e4659f2b6f/test/xkeen.tar.gz)

Изменения с прошлой сборки: [`c4e1df7...6fbfddc`](https://github.com/jameszeroX/XKeen/compare/c4e1df7899c6b57f729dfb3b8da60a0b7e25d247...6fbfddc47c186160fd05614bb78c3f31f3dff343).

###### Коммиты

- Update routing rules, DNS warning, state colors ([`6fbfddc`](https://github.com/jameszeroX/XKeen/commit/6fbfddc47c186160fd05614bb78c3f31f3dff343)) — jameszeroX

---

#### XKeen 2.0.1 Beta (время сборки: 2026-09-25 14:23:48 MSK)

Сборка из [`2bd74e1`](https://github.com/jameszeroX/XKeen/commit/2bd74e1515bb696c1d737c24f04f18edd124d7da).

Скачать: [xkeen.tar.gz](https://github.com/jameszeroX/XKeen/raw/c4e1df7899c6b57f729dfb3b8da60a0b7e25d247/test/xkeen.tar.gz)

Изменения с прошлой сборки: [`8f8d85f...2bd74e1`](https://github.com/jameszeroX/XKeen/compare/8f8d85f8e6a64590a1a2ddb4740fe1094e3e47ee...2bd74e1515bb696c1d737c24f04f18edd124d7da).

###### Коммиты

- Изменений в `scripts/` нет (пересборка).

---

#### XKeen 2.0.1 Beta (время сборки: 2026-09-24 10:09:14 MSK)

Сборка из [`cd258ad`](https://github.com/jameszeroX/XKeen/commit/cd258ad7ec0e114eb91c7acdbfe6c02c7059943d).

Скачать: [xkeen.tar.gz](https://github.com/jameszeroX/XKeen/raw/8f8d85f8e6a64590a1a2ddb4740fe1094e3e47ee/test/xkeen.tar.gz)

Изменения с прошлой сборки: [`7f2a553...cd258ad`](https://github.com/jameszeroX/XKeen/compare/7f2a553033c9fe0266ac156a55524ce92570e4fb...cd258ad7ec0e114eb91c7acdbfe6c02c7059943d).

###### Коммиты

- Bringing the logger command into uniformity ([`cd258ad`](https://github.com/jameszeroX/XKeen/commit/cd258ad7ec0e114eb91c7acdbfe6c02c7059943d)) — jameszeroX

---

#### XKeen 2.0.1 Beta (время сборки: 2026-09-24 09:51:13 MSK)

Сборка из [`4d4c78d`](https://github.com/jameszeroX/XKeen/commit/4d4c78da71f7ce9cfd785217d135739c4f73c680).

Скачать: [xkeen.tar.gz](https://github.com/jameszeroX/XKeen/raw/7f2a553033c9fe0266ac156a55524ce92570e4fb/test/xkeen.tar.gz)

Изменения с прошлой сборки: [`e348382...4d4c78d`](https://github.com/jameszeroX/XKeen/compare/e34838276bd6ae3928d77e5e4fb78ce74cb6c818...4d4c78da71f7ce9cfd785217d135739c4f73c680).

###### Коммиты

- Clarify the comments in the Mihomo configuration template ([`4d4c78d`](https://github.com/jameszeroX/XKeen/commit/4d4c78da71f7ce9cfd785217d135739c4f73c680)) — jameszeroX

---

#### XKeen 2.0.1 Beta (время сборки: 2026-09-23 15:42:39 MSK)

Сборка из [`8855c2b`](https://github.com/jameszeroX/XKeen/commit/8855c2b40c234a51bca73518c36867b5b2e313ff).

Скачать: [xkeen.tar.gz](https://github.com/jameszeroX/XKeen/raw/e34838276bd6ae3928d77e5e4fb78ce74cb6c818/test/xkeen.tar.gz)

Изменения с прошлой сборки: [`6f2d328...8855c2b`](https://github.com/jameszeroX/XKeen/compare/6f2d328e5e8398a01dd0948b88f985d9d69c2f9f...8855c2b40c234a51bca73518c36867b5b2e313ff).

###### Коммиты

- fix: пропускать opkg self-heal при запуске xkeen без аргументов ([`da01964`](https://github.com/jameszeroX/XKeen/commit/da01964836f8ec15a05113292aa7cf1ffb8273ed)) — kittylabassistant

---

#### XKeen 2.0.1 Beta (время сборки: 2026-09-23 11:23:40 MSK)

Сборка из [`f12122c`](https://github.com/jameszeroX/XKeen/commit/f12122c3a1be82a7d2112058b23ac50ed705d0e8).

Скачать: [xkeen.tar.gz](https://github.com/jameszeroX/XKeen/raw/6f2d328e5e8398a01dd0948b88f985d9d69c2f9f/test/xkeen.tar.gz)

Изменения с прошлой сборки: [`da20a5e...f12122c`](https://github.com/jameszeroX/XKeen/compare/da20a5e4d739101f951417754038acaee614631f...f12122c3a1be82a7d2112058b23ac50ed705d0e8).

###### Коммиты

- fix: убрать предсказуемый путь mirror-кэша и future-dated TTL-обход ([`a58094b`](https://github.com/jameszeroX/XKeen/commit/a58094ba0a896ea0d413d53f7d2f679b5f162ce7)) — kittylabassistant
- perf: check_ipv6_active() без форков, через /proc/net/if_inet6 ([`e382837`](https://github.com/jameszeroX/XKeen/commit/e382837c24aeb750341b2ea80adf98acd1187b4e)) — kittylabassistant
- fix: локализовать переменные install_xkeen_rename() через local ([`3ebef09`](https://github.com/jameszeroX/XKeen/commit/3ebef09b26f5ec7c91f339fc7053369c33090721)) — kittylabassistant
- fix: выключить find-process-mode в шаблоне config.yaml Mihomo ([`20fd177`](https://github.com/jameszeroX/XKeen/commit/20fd17744b2e6fb4a8275f3f4f4b90add2af0c49)) — kittylabassistant
- chore: явный PATH в сгенерированном netfilter-хуке proxy.sh ([`fbcf9f2`](https://github.com/jameszeroX/XKeen/commit/fbcf9f2ac20200e28b7672d8aed5b77ce1f089dc)) — kittylabassistant
- chore: удалить подтверждённо мёртвый код (SC2329/SC2034) ([`9d99f99`](https://github.com/jameszeroX/XKeen/commit/9d99f99aa7aa3e488e0ae39493a949f61c293a5d)) — kittylabassistant
- refactor: убрать недостижимую ветку в update_cron_geofile_task() ([`66c0dc9`](https://github.com/jameszeroX/XKeen/commit/66c0dc932cc3b8ad0dd12fa135121fa97e95114b)) — kittylabassistant
- chore: удалить неиспользуемую valid_input=true в choice_geodata() ([`e896095`](https://github.com/jameszeroX/XKeen/commit/e896095797fd824db38585ef07bceb55d9583d47)) — kittylabassistant
- chore: удалить недостижимую авто-ветку в download_xray() ([`b87cb93`](https://github.com/jameszeroX/XKeen/commit/b87cb93bd19846e1b81c0c7e907734d5a67ac2ba)) — kittylabassistant
- docs: пометить тройной дубль curl_api и починить устаревший путь ([`03764bd`](https://github.com/jameszeroX/XKeen/commit/03764bd53888fb4e52c218429667106320ae5400)) — kittylabassistant
- docs: объяснить pidof-гейт вокруг $initd_file stop при смене ядра ([`ef73cdd`](https://github.com/jameszeroX/XKeen/commit/ef73cdd54e31db097b08039ebe9dfe3936b730d9)) — kittylabassistant
- docs: пояснить независимость одноимённых get_exclude_ip4/ip6 ([`55b65f4`](https://github.com/jameszeroX/XKeen/commit/55b65f457b6ad71976ccf9c977f03aacbc500244)) — kittylabassistant
- docs: исправить опечатки в справке, комментариях и wiki ([`1b37fa3`](https://github.com/jameszeroX/XKeen/commit/1b37fa317962fbba0525be705d82499aaec48006)) — kittylabassistant
- docs: зафиксировать причину bash-экспансии в inject_var() ([`deef8d0`](https://github.com/jameszeroX/XKeen/commit/deef8d0c5faef5a646ffaf7a3697a4699858fb14)) — kittylabassistant
- docs: пояснить стоимость парсинга netfilter-хука в 04_register_init.sh ([`4b23436`](https://github.com/jameszeroX/XKeen/commit/4b234366b6f817d4457c62d2dbb2ee624040f59f)) — kittylabassistant
- docs: исправить устаревший размер test_url балансировщика (50 МБ -> 10 МБ) ([`ec84ed0`](https://github.com/jameszeroX/XKeen/commit/ec84ed0c3ef1eb54a1148b293304dc4f0568be00)) — kittylabassistant
- fix: atomic write in delete_cron_geofile() to avoid truncating crontab ([`9613d59`](https://github.com/jameszeroX/XKeen/commit/9613d592c52698b8ca81c519a875b9547e317119)) — kittylabassistant
- fix: атомарная замена S05xkeen в register_xkeen_initd() ([`8da566b`](https://github.com/jameszeroX/XKeen/commit/8da566b3069ace10f410b57dcec38b4515648494)) — kittylabassistant
- fix: atomic write of opkg status_file, awk-based delete_register_* ([`5be7f3e`](https://github.com/jameszeroX/XKeen/commit/5be7f3edaa017e7f31be1aea0e7c1e842966c7a2)) — kittylabassistant
- fix: атомарная запись S05xkeen и списков портов через target.tmp.$$ ([`b2f4e00`](https://github.com/jameszeroX/XKeen/commit/b2f4e0099431a4b1dfd1bc446550508b9ff22994)) — kittylabassistant
- fix: атомарная запись S05crond в register_cron_initd() ([`eab9324`](https://github.com/jameszeroX/XKeen/commit/eab932414d0fcf1316700db295b604fbfecbc564)) — kittylabassistant
- fix: подтверждение перед восстановлением из бэкапа (-kbr/-xbr/-mbr) ([`7e9e14c`](https://github.com/jameszeroX/XKeen/commit/7e9e14c7b949caf23a99c7310ec9f81b935215a6)) — kittylabassistant
- fix: не дублировать GET к GitHub API за digest'ом релиза ([`af15399`](https://github.com/jameszeroX/XKeen/commit/af1539991cc21f3112b8d859badbe28d6c8a7bd7)) — kittylabassistant
- fix: choice_xray_core/choice_mihomo_core возвращают 1 при отказе смены ядра ([`7ad7e05`](https://github.com/jameszeroX/XKeen/commit/7ad7e05e11b3c550bcab99b4cf902648ddb46a70)) — kittylabassistant
- fix: choice_geodata() отклоняет конфликтующий multi-select geo-меню ([`57e8b9e`](https://github.com/jameszeroX/XKeen/commit/57e8b9e29b5feeb10baccf04466d70ba23365ef4)) — kittylabassistant
- fix: закрыть CPU-spin busy-loop без TTY в 4 read-меню ([`112b2aa`](https://github.com/jameszeroX/XKeen/commit/112b2aa4541e4a792fcdf42ed0ed1b67337883cf)) — kittylabassistant
- fix: check owner pid before releasing cold_start guard ([`10505e9`](https://github.com/jameszeroX/XKeen/commit/10505e95bfc1676a486ca66fe3c8c483988bd76d)) — kittylabassistant
- fix: убрать восьмеричный разбор в форматировании часа/минуты cron ([`e9a4058`](https://github.com/jameszeroX/XKeen/commit/e9a40588dc14ba6e241cf7964c940aeda5f0e0f9)) — kittylabassistant
- fix: -start/-stop/-restart/-status возвращают реальный код завершения ([`3dc8320`](https://github.com/jameszeroX/XKeen/commit/3dc8320615f97f4b3ae6d4e8f68bdb092d17edf9)) — kittylabassistant
- fix: resolve_dscp_force_proxy — опечатка регрессии a889bf3 (name_policy_full вместо policy_mark_full) ([`a8abd2a`](https://github.com/jameszeroX/XKeen/commit/a8abd2a5d64df11076883753e91ef27712e2a7e6)) — kittylabassistant
- fix: не создавать симлинк zkeen(ip) при неудачной загрузке ([`3098a65`](https://github.com/jameszeroX/XKeen/commit/3098a652b66fe2c08a3df02affd42a339545122e)) — kittylabassistant
- fix: проверять SHA-256 геофайлов и geoipset перед установкой ([`402a281`](https://github.com/jameszeroX/XKeen/commit/402a281a6ffdd4db37d0bdeb3a95895141cbfd2f)) — kittylabassistant
- fix: сериализовать load_geoipset() mkdir-локом против гонки на tmp-наборе ([`789ddde`](https://github.com/jameszeroX/XKeen/commit/789dddea2391ce586c6ba91c4ad638938889b31c)) — kittylabassistant
- fix: якорный паттерн в _validate_geoipset_v6 ([`35acdb8`](https://github.com/jameszeroX/XKeen/commit/35acdb8c175869a0e9ada503451fc4a92e756ae4)) — kittylabassistant
- perf: не перезаписывать proxy.sh и schedule-хук, если содержимое не изменилось ([`ffadb42`](https://github.com/jameszeroX/XKeen/commit/ffadb427e0ab7fddb997a0c0865630a27627816c)) — kittylabassistant
- fix: чистить $mtmp_dir на всех ветках ошибок install_mihomo() ([`b20b9a8`](https://github.com/jameszeroX/XKeen/commit/b20b9a878ee447f5054f3643c3701e767830691e)) — kittylabassistant
- fix: бэкап и откат xkeen-бинарника в install_xkeen() симметрично дереву ([`b5947d5`](https://github.com/jameszeroX/XKeen/commit/b5947d55723925c84348bdc19ae810b7e93d264c)) — kittylabassistant
- fix: заменить xargs на sed-тримминг для rci_token/gh_proxy ([`f9f1259`](https://github.com/jameszeroX/XKeen/commit/f9f125968967e28169617ceb0e026bbdba63a462)) — kittylabassistant
- fix: устранить TOCTOU-гонку при реклейме протухшего lock ([`a22260c`](https://github.com/jameszeroX/XKeen/commit/a22260ca30a3871a6e78b0fdd1a0e34a3a5398fc)) — kittylabassistant
- fix: mihomo_installed больше не зависит от здоровья yq -V ([`aff0008`](https://github.com/jameszeroX/XKeen/commit/aff00082f8852c910ea4569caf1154588b26ab69)) — kittylabassistant
- fix: ресинхронизация ipver-флагов в netfilter.d-хуке по $type ([`acee677`](https://github.com/jameszeroX/XKeen/commit/acee677827774460056c95072ec5c893bbbb1d52)) — kittylabassistant
- fix: перенести сентинел opkg_updated из /tmp в защищённый rundir ([`77b78a9`](https://github.com/jameszeroX/XKeen/commit/77b78a92a901e4d38316dafaa2fcba00cd32d1f3)) — kittylabassistant
- fix: не терять следующий флаг после -ap/-dp/-ape/-dpe ([`2efbd9a`](https://github.com/jameszeroX/XKeen/commit/2efbd9a197fd036c74698aba0cb35099b8b4bf81)) — kittylabassistant
- fix: ловить 401 и добавить таймаут в top-level проверку RCI-токена ([`c569b7b`](https://github.com/jameszeroX/XKeen/commit/c569b7b38bac37a1bbd60cecde763d77b0e4de63)) — kittylabassistant
- fix: не блокировать stop/status в S05xkeen недействительным rci_token ([`a78dc50`](https://github.com/jameszeroX/XKeen/commit/a78dc5041e4711061b3046011de5c6a55f686b36)) — kittylabassistant
- fix: добавить -r к read -p в preinstall_warn ([`9f16db4`](https://github.com/jameszeroX/XKeen/commit/9f16db4d25941ff2b73d836fb8842f4b260c6d58)) — kittylabassistant
- fix: сделать путь tmp_status_file в fixed_register_packages() явным ([`ad9de8f`](https://github.com/jameszeroX/XKeen/commit/ad9de8fe2272f00b78082430bb70c4591c74deba)) — kittylabassistant
- fix: удалять мусорную _xkeen при частичном сбое restore_backup_xkeen ([`c44ec48`](https://github.com/jameszeroX/XKeen/commit/c44ec483facd004e9b73c1a9c80b6c2bc0a403ea)) — kittylabassistant
- fix: safe-replace конфигов Mihomo/Xray при восстановлении из бэкапа ([`93510b1`](https://github.com/jameszeroX/XKeen/commit/93510b1dded773662bd1b38f3f578a634192c7c8)) — kittylabassistant
- fix: убрать предсказуемый путь sb_rule_tmp из общего /opt/tmp ([`9222372`](https://github.com/jameszeroX/XKeen/commit/9222372e37eef074a6a1a2f40ef520f3bf4e260b)) — kittylabassistant
- fix: восстанавливать chmod 600 на xkeen.json в sb_write_setting() ([`052362a`](https://github.com/jameszeroX/XKeen/commit/052362ab4d02ce6d935ab614f8edf25224a348a0)) — kittylabassistant
- fix: гейт минимальной версии Xray-core перед проверкой api балансировки ([`1975ce8`](https://github.com/jameszeroX/XKeen/commit/1975ce8aa3e146a9c64c98d004fe3007b4da928b)) — kittylabassistant
- fix: форсировать base-10 в wait_for_ready, чтобы "08"/"09" не валили арифметику ([`ec7cc24`](https://github.com/jameszeroX/XKeen/commit/ec7cc24341c169228a4b08d2a696751e376d26ce)) — kittylabassistant
- fix: синхронизировать санитизацию входа в load_geoipset и load_ipset ([`55a17e8`](https://github.com/jameszeroX/XKeen/commit/55a17e8adc099a84d8b8a06b797f6aee0fdbd7e5)) — kittylabassistant
- fix: local IFS в tests_ports_client, чтобы не текла в диспетчер ([`2fccc21`](https://github.com/jameszeroX/XKeen/commit/2fccc21949b35be65b13266a74896e600ed0a717)) — kittylabassistant
- fix: не вызывать clear без проверки TTY ([`7b9d2b4`](https://github.com/jameszeroX/XKeen/commit/7b9d2b474b8133ed075fac53b2d9f13d11b4849c)) — kittylabassistant
- fix: убрать двойные пустые строки в сообщении об ошибке версии XKeen ([`af0fd81`](https://github.com/jameszeroX/XKeen/commit/af0fd811e859503a4891c61604e262965453e9bc)) — kittylabassistant
- fix: усечь xkeen-detached.log при self-detach ([`d0492be`](https://github.com/jameszeroX/XKeen/commit/d0492be9f9d309722334f52ebd81d87a9eafaf6b)) — kittylabassistant
- fix: единый netstat и корректный разбор [addr]:port в tests_ports_client ([`4f0c44d`](https://github.com/jameszeroX/XKeen/commit/4f0c44d3c61e5fe7bdcb7174c3f96753a34125e2)) — kittylabassistant
- perf: убрать повторный echo|tr|sed разбор портов в add_multiport_rules ([`05fccee`](https://github.com/jameszeroX/XKeen/commit/05fccee2b4cc45fc04531d85e875858db27f35b5)) — kittylabassistant
- perf: пропускать лишний chmod в _xkeen_secure_rundir на верифицированной ветке ([`3472c6e`](https://github.com/jameszeroX/XKeen/commit/3472c6e88b73e5c5ddc799636cf841d7f043439a)) — kittylabassistant
- refactor: убрать недостижимую ветку и no-op sed в choice_add_proxy_cores ([`339283d`](https://github.com/jameszeroX/XKeen/commit/339283da0ec63c8d1366c3278fc630f0a7efaf8c)) — kittylabassistant
- refactor: убрать дублирующиеся вызовы uname -r в S05xkeen ([`abee901`](https://github.com/jameszeroX/XKeen/commit/abee9012370bdd024cb9315c1d168cb297ed5b8a)) — kittylabassistant
- refactor: батчевый ipset restore для deny-MAC вместо построчного add ([`e02cc0b`](https://github.com/jameszeroX/XKeen/commit/e02cc0ba7be776f76420fa9ece70daa550a8265e)) — kittylabassistant
- perf: кэшировать разбор xkeen.json в S05xkeen за один запуск процесса ([`5b43372`](https://github.com/jameszeroX/XKeen/commit/5b433723a03be1f900bb869d42b375a423912081)) — kittylabassistant
- refactor: пропускать opkg self-heal на -sbt и help/meta-командах ([`ca2e7d3`](https://github.com/jameszeroX/XKeen/commit/ca2e7d345c2bc9a4965f1b63247567f02daf7558)) — kittylabassistant
- fix: заменить GNU-only \s на [[:space:]] в grep -E ([`ac6c93b`](https://github.com/jameszeroX/XKeen/commit/ac6c93b5c90285a88460abd4af7afb0373f533b9)) — kittylabassistant
- fix: сообщение об отсутствующем RCI-токене перенаправлено в stderr ([`9693446`](https://github.com/jameszeroX/XKeen/commit/9693446e8263ca572e6a97c1200f2770756cf379)) — kittylabassistant
- fix: xkeen -ug не обновляет пользовательские geodata без стандартных баз ([`55fb20b`](https://github.com/jameszeroX/XKeen/commit/55fb20b40c88eb8137079d9fd8abe3860763f8f3)) — kittylabassistant
- fix: показывать help при запуске xkeen без аргументов ([`20019be`](https://github.com/jameszeroX/XKeen/commit/20019be80a9dda28a8506d438c7ed5f8a401f612)) — kittylabassistant
- fix: staging+verify до перезаписи install_dir/yq, -uy проверяет код возврата ([`b43b9ac`](https://github.com/jameszeroX/XKeen/commit/b43b9ac4e8f3b792c70e05523b1565d3b3279f84)) — kittylabassistant
- perf: кэшировать разбор xkeen.json на один инвокейшн ([`47932b2`](https://github.com/jameszeroX/XKeen/commit/47932b29b87127bc3500fb1fdc1694651828e317)) — kittylabassistant
- fix: добавить проверку наличия xray перед сменой ядра в choice_xray_core() ([`a786708`](https://github.com/jameszeroX/XKeen/commit/a78670857a2ea09a06c6e6632eac098c7c2923cd)) — kittylabassistant
- perf: кэшировать разбор config.yaml Mihomo в горячем пути DSCP force-proxy ([`04bcff6`](https://github.com/jameszeroX/XKeen/commit/04bcff6ef98fda91d91f69b2010fec16a9afe256)) — kittylabassistant
- refactor: remove_ports_from_list — однопроходный awk вместо цикла с фиксированием пайплайна ([`ab356e0`](https://github.com/jameszeroX/XKeen/commit/ab356e0e0544a5f65f4636bc75fd7900dc5bce18)) — kittylabassistant
- fix: сузить regex детекции geofile-cron задачи в общем crontab root ([`c61239f`](https://github.com/jameszeroX/XKeen/commit/c61239f278c430b2d439e8ddcaa5692674d82292)) — jameszeroX
- fix: сузить regex детекции geofile-cron задачи в общем crontab root ([`456b6d8`](https://github.com/jameszeroX/XKeen/commit/456b6d835a38b9b43071e5b9df71559de54fde0e)) — jameszeroX
- fix: сузить regex детекции geofile-cron задачи в общем crontab root ([`1b6c390`](https://github.com/jameszeroX/XKeen/commit/1b6c390528331f499bdd5cd724912e2821498248)) — kittylabassistant
- Refactor IPv6 checks, mihomo listeners, logging ([`f12122c`](https://github.com/jameszeroX/XKeen/commit/f12122c3a1be82a7d2112058b23ac50ed705d0e8)) — jameszeroX

---

#### XKeen 2.0.1 Beta (время сборки: 2026-09-18 09:04:09 MSK)

Сборка из [`dbfa06e`](https://github.com/jameszeroX/XKeen/commit/dbfa06e742c73c483ec01135b73d120a0c9e4919).

Скачать: [xkeen.tar.gz](https://github.com/jameszeroX/XKeen/raw/da20a5e4d739101f951417754038acaee614631f/test/xkeen.tar.gz)

Изменения с прошлой сборки: [`a04b49e...dbfa06e`](https://github.com/jameszeroX/XKeen/compare/a04b49e1947e2b5edd0c3c4287a9fecd7ba0cfb8...dbfa06e742c73c483ec01135b73d120a0c9e4919).

###### Коммиты

- Support mark/mask pairs in nfqws mark handling ([`dbfa06e`](https://github.com/jameszeroX/XKeen/commit/dbfa06e742c73c483ec01135b73d120a0c9e4919)) — jameszeroX

---

#### XKeen 2.0.1 Beta (время сборки: 2026-09-17 18:10:01 MSK)

Сборка из [`d2902d7`](https://github.com/jameszeroX/XKeen/commit/d2902d7da7df3675561b8b02c538fec9799941cd).

Скачать: [xkeen.tar.gz](https://github.com/jameszeroX/XKeen/raw/a04b49e1947e2b5edd0c3c4287a9fecd7ba0cfb8/test/xkeen.tar.gz)

Изменения с прошлой сборки: [`ea7376d...d2902d7`](https://github.com/jameszeroX/XKeen/compare/ea7376d6f6fc2b3d6dfc1dcd4d5e9b68ac069e97...d2902d7da7df3675561b8b02c538fec9799941cd).

###### Коммиты

- Add nfqws_mark and generalize mark processing ([`d2902d7`](https://github.com/jameszeroX/XKeen/commit/d2902d7da7df3675561b8b02c538fec9799941cd)) — jameszeroX

---

#### XKeen 2.0.1 Beta (время сборки: 2026-09-16 12:31:53 MSK)

Сборка из [`adeba57`](https://github.com/jameszeroX/XKeen/commit/adeba57ee4c3b2f60d6876129c508d078997f337).

Скачать: [xkeen.tar.gz](https://github.com/jameszeroX/XKeen/raw/ea7376d6f6fc2b3d6dfc1dcd4d5e9b68ac069e97/test/xkeen.tar.gz)

Изменения с прошлой сборки: [`51725f5...adeba57`](https://github.com/jameszeroX/XKeen/compare/51725f5a7eab27d64d37c68911839e589aaed057...adeba57ee4c3b2f60d6876129c508d078997f337).

###### Коммиты

- Add src match for user_exclude sets in iptables ([`adeba57`](https://github.com/jameszeroX/XKeen/commit/adeba57ee4c3b2f60d6876129c508d078997f337)) — jameszeroX

---

#### XKeen 2.0.1 Beta (время сборки: 2026-09-15 09:16:02 MSK)

Сборка из [`694d60d`](https://github.com/jameszeroX/XKeen/commit/694d60dc0021212ad48c0b00f30f76546f59376e).

Скачать: [xkeen.tar.gz](https://github.com/jameszeroX/XKeen/raw/51725f5a7eab27d64d37c68911839e589aaed057/test/xkeen.tar.gz)

Изменения с прошлой сборки: [`62b054f...694d60d`](https://github.com/jameszeroX/XKeen/compare/62b054f490f579dcca7bc9979dda92e093ed4746...694d60dc0021212ad48c0b00f30f76546f59376e).

###### Коммиты

- Refine install messages and Mihomo size check ([`694d60d`](https://github.com/jameszeroX/XKeen/commit/694d60dc0021212ad48c0b00f30f76546f59376e)) — jameszeroX

---

#### XKeen 2.0.1 Beta (время сборки: 2026-09-14 18:41:24 MSK)

Сборка из [`6a4e6e9`](https://github.com/jameszeroX/XKeen/commit/6a4e6e970a5b8cd667825e72cb2e64eb51fd411b).

Скачать: [xkeen.tar.gz](https://github.com/jameszeroX/XKeen/raw/62b054f490f579dcca7bc9979dda92e093ed4746/test/xkeen.tar.gz)

Изменения с прошлой сборки: [`412c6da...6a4e6e9`](https://github.com/jameszeroX/XKeen/compare/412c6da0923df77a150cfd647a95560c78323df4...6a4e6e970a5b8cd667825e72cb2e64eb51fd411b).

###### Коммиты

- Улучшить сообщения проверки SHA-256 ([`6a4e6e9`](https://github.com/jameszeroX/XKeen/commit/6a4e6e970a5b8cd667825e72cb2e64eb51fd411b)) — jameszeroX

---

#### XKeen 2.0.1 Beta (время сборки: 2026-09-13 19:47:00 MSK)

Сборка из [`ec37049`](https://github.com/jameszeroX/XKeen/commit/ec37049287b7f882a3ec88875716a339e488f08a).

Скачать: [xkeen.tar.gz](https://github.com/jameszeroX/XKeen/raw/412c6da0923df77a150cfd647a95560c78323df4/test/xkeen.tar.gz)

Изменения с прошлой сборки: [`6aef26d...ec37049`](https://github.com/jameszeroX/XKeen/compare/6aef26d73899bc3f7611f0c4aedb847dc119f81e...ec37049287b7f882a3ec88875716a339e488f08a).

###### Коммиты

- refactor: 01_delete_geofile.sh ([`ec37049`](https://github.com/jameszeroX/XKeen/commit/ec37049287b7f882a3ec88875716a339e488f08a)) — jameszeroX

---

#### XKeen 2.0.1 Beta (время сборки: 2026-09-13 16:57:46 MSK)

Сборка из [`3b26e33`](https://github.com/jameszeroX/XKeen/commit/3b26e33b062004dc5bef5ac7a50fa122ebb9289e).

Скачать: [xkeen.tar.gz](https://github.com/jameszeroX/XKeen/raw/6aef26d73899bc3f7611f0c4aedb847dc119f81e/test/xkeen.tar.gz)

Изменения с прошлой сборки: [`393ede3...3b26e33`](https://github.com/jameszeroX/XKeen/compare/393ede348fbb80279fd5efc2c0c0552c21520ae3...3b26e33b062004dc5bef5ac7a50fa122ebb9289e).

###### Коммиты

- fix: improve iptables restore retries and fd guard ([`3b26e33`](https://github.com/jameszeroX/XKeen/commit/3b26e33b062004dc5bef5ac7a50fa122ebb9289e)) — jameszeroX

---

#### XKeen 2.0.1 Beta (время сборки: 2026-09-07 08:43:56 MSK)

Сборка из [`c848d35`](https://github.com/jameszeroX/XKeen/commit/c848d35a60e12b0ed79c4848dbac1b2eae92446a).

Скачать: [xkeen.tar.gz](https://github.com/jameszeroX/XKeen/raw/393ede348fbb80279fd5efc2c0c0552c21520ae3/test/xkeen.tar.gz)

Изменения с прошлой сборки: [`57edf5f...c848d35`](https://github.com/jameszeroX/XKeen/compare/57edf5f01f465c6572febf5c2c5478fc6d1e3583...c848d35a60e12b0ed79c4848dbac1b2eae92446a).

###### Коммиты

- refactor: detect Keenetic SSL port for port setup ([`c848d35`](https://github.com/jameszeroX/XKeen/commit/c848d35a60e12b0ed79c4848dbac1b2eae92446a)) — jameszeroX

---

#### XKeen 2.0.1 Beta (время сборки: 2026-09-06 10:40:27 MSK)

Сборка из [`82039ab`](https://github.com/jameszeroX/XKeen/commit/82039ab8fdab94304ff47d7a3d31acc394382023).

Скачать: [xkeen.tar.gz](https://github.com/jameszeroX/XKeen/raw/57edf5f01f465c6572febf5c2c5478fc6d1e3583/test/xkeen.tar.gz)

Изменения с прошлой сборки: [`e461c4e...82039ab`](https://github.com/jameszeroX/XKeen/compare/e461c4e9964fb8ac78e5fe01aa2e27ab980af712...82039ab8fdab94304ff47d7a3d31acc394382023).

###### Коммиты

- fix: use default port 443 fallback when retrieving Keenetic ports for TProxy ([`82039ab`](https://github.com/jameszeroX/XKeen/commit/82039ab8fdab94304ff47d7a3d31acc394382023)) — jameszeroX

---

#### XKeen 2.0.1 Beta (время сборки: 2026-08-31 09:19:12 MSK)

Сборка из [`bb4060d`](https://github.com/jameszeroX/XKeen/commit/bb4060d6a87364eff8314fa723a168454df372bd).

Скачать: [xkeen.tar.gz](https://github.com/jameszeroX/XKeen/raw/e461c4e9964fb8ac78e5fe01aa2e27ab980af712/test/xkeen.tar.gz)

Изменения с прошлой сборки: [`b25159e...bb4060d`](https://github.com/jameszeroX/XKeen/compare/b25159e7c20d7b62bd3722c2dbfa48a5ddfdb6c2...bb4060d6a87364eff8314fa723a168454df372bd).

###### Коммиты

- refactor: rework IPv6 detection and RCI readiness checks ([`bb4060d`](https://github.com/jameszeroX/XKeen/commit/bb4060d6a87364eff8314fa723a168454df372bd)) — jameszeroX

---

#### XKeen 2.0.1 Beta (время сборки: 2026-08-27 09:44:27 MSK)

Сборка из [`7b657a5`](https://github.com/jameszeroX/XKeen/commit/7b657a558a78a84d938b4a459db0fafce80159d7).

Скачать: [xkeen.tar.gz](https://github.com/jameszeroX/XKeen/raw/b25159e7c20d7b62bd3722c2dbfa48a5ddfdb6c2/test/xkeen.tar.gz)

Изменения с прошлой сборки: [`fb7ca28...7b657a5`](https://github.com/jameszeroX/XKeen/compare/fb7ca281a2e37df805fb69c5ffff81c9721efb4c...7b657a558a78a84d938b4a459db0fafce80159d7).

###### Коммиты

- fix: increase free space requirements and reorder tunnel config fields ([`7b657a5`](https://github.com/jameszeroX/XKeen/commit/7b657a558a78a84d938b4a459db0fafce80159d7)) — jameszeroX

---

#### XKeen 2.0.1 Beta (время сборки: 2026-08-24 09:09:52 MSK)

Сборка из [`e8c488c`](https://github.com/jameszeroX/XKeen/commit/e8c488c098d95d90e1cf9391d43416ce564cf0f4).

Скачать: [xkeen.tar.gz](https://github.com/jameszeroX/XKeen/raw/fb7ca281a2e37df805fb69c5ffff81c9721efb4c/test/xkeen.tar.gz)

Изменения с прошлой сборки: [`2a29a3e...e8c488c`](https://github.com/jameszeroX/XKeen/compare/2a29a3ebd2975f2269725ceac98ffee56d9f40fd...e8c488c098d95d90e1cf9391d43416ce564cf0f4).

###### Коммиты

- fix: use `allowedNetwork` for transparent inbound registration ([`e8c488c`](https://github.com/jameszeroX/XKeen/commit/e8c488c098d95d90e1cf9391d43416ce564cf0f4)) — jameszeroX

---

#### XKeen 2.0.1 Beta (время сборки: 2026-08-17 12:51:26 MSK)

Сборка из [`5086aff`](https://github.com/jameszeroX/XKeen/commit/5086aff704bedb7812086c7b2bad3f54f6af64e6).

Скачать: [xkeen.tar.gz](https://github.com/jameszeroX/XKeen/raw/2a29a3ebd2975f2269725ceac98ffee56d9f40fd/test/xkeen.tar.gz)

Изменения с прошлой сборки: [`5013266...5086aff`](https://github.com/jameszeroX/XKeen/compare/50132669b0faa1e6018f5537b43d82a5c658fce7...5086aff704bedb7812086c7b2bad3f54f6af64e6).

###### Коммиты

- fix: always require RCI access and add documentation IPs to proxy exclusion lists ([`5086aff`](https://github.com/jameszeroX/XKeen/commit/5086aff704bedb7812086c7b2bad3f54f6af64e6)) — jameszeroX

---

#### XKeen 2.0.1 Beta (время сборки: 2026-08-12 11:10:28 MSK)

Сборка из [`3dd726a`](https://github.com/jameszeroX/XKeen/commit/3dd726a6e3a154b4989c282e6f11d8f35945067e).

Скачать: [xkeen.tar.gz](https://github.com/jameszeroX/XKeen/raw/50132669b0faa1e6018f5537b43d82a5c658fce7/test/xkeen.tar.gz)

Изменения с прошлой сборки: [`88f9e02...3dd726a`](https://github.com/jameszeroX/XKeen/compare/88f9e02ac814f90ba08b021dd159af11f50e5d0e...3dd726a6e3a154b4989c282e6f11d8f35945067e).

###### Коммиты

- fix: validate xkeen.json syntax before modifying configuration ([`3dd726a`](https://github.com/jameszeroX/XKeen/commit/3dd726a6e3a154b4989c282e6f11d8f35945067e)) — jameszeroX

---

#### XKeen 2.0.1 Beta (время сборки: 2026-08-08 12:54:43 MSK)

Сборка из [`8ea0230`](https://github.com/jameszeroX/XKeen/commit/8ea02307ab9cf4a113b99d5a8ac23ceb2052a556).

Скачать: [xkeen.tar.gz](https://github.com/jameszeroX/XKeen/raw/88f9e02ac814f90ba08b021dd159af11f50e5d0e/test/xkeen.tar.gz)

Изменения с прошлой сборки: [`6c17e22...8ea0230`](https://github.com/jameszeroX/XKeen/compare/6c17e22f75a6bea1a2821da906f19e3276154079...8ea02307ab9cf4a113b99d5a8ac23ceb2052a556).

###### Коммиты

- refactor: extract common functions to shared info module ([`8ea0230`](https://github.com/jameszeroX/XKeen/commit/8ea02307ab9cf4a113b99d5a8ac23ceb2052a556)) — jameszeroX

---

#### XKeen 2.0.1 Beta (время сборки: 2026-08-07 09:24:14 MSK)

Сборка из [`f647608`](https://github.com/jameszeroX/XKeen/commit/f647608649451e6c504517ca691e094b1879a590).

Скачать: [xkeen.tar.gz](https://github.com/jameszeroX/XKeen/raw/6c17e22f75a6bea1a2821da906f19e3276154079/test/xkeen.tar.gz)

Изменения с прошлой сборки: [`31b75a5...f647608`](https://github.com/jameszeroX/XKeen/compare/31b75a5cc0a2c3902a7e3d6b1a3a2a85a5faf954...f647608649451e6c504517ca691e094b1879a590).

###### Коммиты

- fix: replace minisig-based XKeen verification with universal GitHub SHA-256 checks ([`f647608`](https://github.com/jameszeroX/XKeen/commit/f647608649451e6c504517ca691e094b1879a590)) — jameszeroX

---

#### XKeen 2.0.1 Beta (время сборки: 2026-08-05 09:42:55 MSK)

Сборка из [`e2d7a5f`](https://github.com/jameszeroX/XKeen/commit/e2d7a5f052f20ae4315eb2f248fedf8e564ddf1f).

Скачать: [xkeen.tar.gz](https://github.com/jameszeroX/XKeen/raw/31b75a5cc0a2c3902a7e3d6b1a3a2a85a5faf954/test/xkeen.tar.gz)

Изменения с прошлой сборки: [`218500f...e2d7a5f`](https://github.com/jameszeroX/XKeen/compare/218500f8fb704c3aa1ca27666f94dc8053054157...e2d7a5f052f20ae4315eb2f248fedf8e564ddf1f).

###### Коммиты

- refactor: simplify killswitch config and mask IPs in diagnostics ([`e2d7a5f`](https://github.com/jameszeroX/XKeen/commit/e2d7a5f052f20ae4315eb2f248fedf8e564ddf1f)) — jameszeroX

---

#### XKeen 2.0.1 Beta (время сборки: 2026-08-03 14:04:17 MSK)

Сборка из [`2b7276d`](https://github.com/jameszeroX/XKeen/commit/2b7276d4338df51b2b61819454add9a7d8282df7).

Скачать: [xkeen.tar.gz](https://github.com/jameszeroX/XKeen/raw/218500f8fb704c3aa1ca27666f94dc8053054157/test/xkeen.tar.gz)

Изменения с прошлой сборки: [`bf95465...2b7276d`](https://github.com/jameszeroX/XKeen/compare/bf95465030cc420deeec73ec335bb7df479fa75b...2b7276d4338df51b2b61819454add9a7d8282df7).

###### Коммиты

- refactor: move speed balancer config under xray namespace ([`2b7276d`](https://github.com/jameszeroX/XKeen/commit/2b7276d4338df51b2b61819454add9a7d8282df7)) — jameszeroX

---

#### XKeen 2.0.1 Beta (время сборки: 2026-08-03 13:56:23 MSK)

Сборка из [`af97bb2`](https://github.com/jameszeroX/XKeen/commit/af97bb215ac61b9d710b95bc49b0fdd9ba93911a).

Скачать: [xkeen.tar.gz](https://github.com/jameszeroX/XKeen/raw/bf95465030cc420deeec73ec335bb7df479fa75b/test/xkeen.tar.gz)

Изменения с прошлой сборки: [`05004a1...af97bb2`](https://github.com/jameszeroX/XKeen/compare/05004a1575b3e76289cc9957ad045f77cc031135...af97bb215ac61b9d710b95bc49b0fdd9ba93911a).

###### Коммиты

- Add release signature verification plumbing ([`6288734`](https://github.com/jameszeroX/XKeen/commit/6288734390e9bdb486a8891a020c66c9f3364fd4)) — Dmitry Samokhvalov
- Isolate download workspaces and soften signing rollout ([`cb71cb5`](https://github.com/jameszeroX/XKeen/commit/cb71cb5d7d88f4b3a66344006d3fc9a75f39f453)) — Dmitry Samokhvalov
- Verify core downloads against upstream SHA256 ([`5624d08`](https://github.com/jameszeroX/XKeen/commit/5624d08e67e4cc5c6583dfd0897ff231f0c7ae84)) — Dmitry Samokhvalov
- Harden unavailable download verification paths ([`d0e7084`](https://github.com/jameszeroX/XKeen/commit/d0e70849d770bc4cccc18dba990ecd60b73e2233)) — Dmitry Samokhvalov
- Make XKeen installs and secrets atomic ([`22b4c38`](https://github.com/jameszeroX/XKeen/commit/22b4c38c3bfca6df5ddfd4505d072d98e21bc0be)) — Dmitry Samokhvalov
- Restore caller umask after config creation ([`81f5fe8`](https://github.com/jameszeroX/XKeen/commit/81f5fe81087aca26bc4725bfb85eb0e7caf5f7ca)) — Dmitry Samokhvalov
- Make proxy lifecycle failures visible ([`db40b46`](https://github.com/jameszeroX/XKeen/commit/db40b46f9b440b26544282570ed001e25f083e68)) — Dmitry Samokhvalov
- Require successful netfilter hook application ([`0fd96d7`](https://github.com/jameszeroX/XKeen/commit/0fd96d754b10c41ce9aaeb36b7a3f52b544a5b4c)) — Dmitry Samokhvalov
- Add opt-in proxy kill switch ([`d13f0ec`](https://github.com/jameszeroX/XKeen/commit/d13f0ecf8faaf29369d34699789fcac77c03ccd7)) — Dmitry Samokhvalov
- Cache last successful policy mark ([`e497521`](https://github.com/jameszeroX/XKeen/commit/e497521c82b79c7cc30dc44a07e16bba0f37414e)) — Dmitry Samokhvalov
- Preserve kill-switch policy marks after crashes ([`f34eaff`](https://github.com/jameszeroX/XKeen/commit/f34eaff5de485fd833559f16bf3f58a9ca6a4ce2)) — Dmitry Samokhvalov
- kill-switch: drop no-op connmark rule, keep packet-mark match ([`2481742`](https://github.com/jameszeroX/XKeen/commit/24817425e6ae601314ebe138b7422934073b38ef)) — Dmitry Samokhvalov
- Harden hook renew and boot readiness ([`7838f7d`](https://github.com/jameszeroX/XKeen/commit/7838f7d8dec5809a201eb053278ed3f1399823fa)) — Dmitry Samokhvalov
- Refill empty geo sets on unchanged WAN ([`af97bb2`](https://github.com/jameszeroX/XKeen/commit/af97bb215ac61b9d710b95bc49b0fdd9ba93911a)) — Dmitry Samokhvalov

---

#### XKeen 2.0.1 Beta (время сборки: 2026-08-03 12:16:07 MSK)

Сборка из [`8eb6e4c`](https://github.com/jameszeroX/XKeen/commit/8eb6e4cc7b9843c944331ff3c8b0f7a6686fd7d1).

Скачать: [xkeen.tar.gz](https://github.com/jameszeroX/XKeen/raw/05004a1575b3e76289cc9957ad045f77cc031135/test/xkeen.tar.gz)

Изменения с прошлой сборки: [`c60e747...8eb6e4c`](https://github.com/jameszeroX/XKeen/compare/c60e747baff3dd91fd7edea3d570dab81e16e0c3...8eb6e4cc7b9843c944331ff3c8b0f7a6686fd7d1).

###### Коммиты

- Harden XKeen runtime state ([`e8b6fa1`](https://github.com/jameszeroX/XKeen/commit/e8b6fa1170eb499f830e5211617edc3564b4c488)) — Dmitry Samokhvalov
- Fix staged netfilter hook generation ([`8eb6e4c`](https://github.com/jameszeroX/XKeen/commit/8eb6e4cc7b9843c944331ff3c8b0f7a6686fd7d1)) — Dmitry Samokhvalov

---

#### XKeen 2.0.1 Beta (время сборки: 2026-08-01 13:13:52 MSK)

Сборка из [`5532578`](https://github.com/jameszeroX/XKeen/commit/55325784e6e091605ff8227896a9a984f3337b5e).

Скачать: [xkeen.tar.gz](https://github.com/jameszeroX/XKeen/raw/c60e747baff3dd91fd7edea3d570dab81e16e0c3/test/xkeen.tar.gz)

Изменения с прошлой сборки: [`434af49...5532578`](https://github.com/jameszeroX/XKeen/compare/434af49098f2361a41894be1e6ffc4771567e792...55325784e6e091605ff8227896a9a984f3337b5e).

###### Коммиты

- fix: atomic XKeen unpack and archive integrity checks ([`ab478fe`](https://github.com/jameszeroX/XKeen/commit/ab478fe75cd5fc9ee3c25b1b3407f2fff3afcce0)) — Dmitry Samokhvalov
- feat: mihomo geo-auto-update defaults and core-aware -ug ([`42b98f2`](https://github.com/jameszeroX/XKeen/commit/42b98f29de61984cc6567b8f7f7e8e935e1896fb)) — Dmitry Samokhvalov
- feat: configurable GOMEMLIMIT for mihomo (default 50% RAM) ([`dc7ef1e`](https://github.com/jameszeroX/XKeen/commit/dc7ef1ec64d61f534141dd04a60c3cfc2c07390b)) — Dmitry Samokhvalov
- perf: skip netfilter hook work when WAN IP is unchanged ([`72eec09`](https://github.com/jameszeroX/XKeen/commit/72eec09db1b64e3412904bde474adfd51fa2b387)) — Dmitry Samokhvalov
- fix: harden netfilter hook against DHCP renew races ([`37dc287`](https://github.com/jameszeroX/XKeen/commit/37dc2879daa0ba985c3195bb2297868165f0d9f9)) — Dmitry Samokhvalov
- fix: serialize clean_firewall and emergency_clear ([`5532578`](https://github.com/jameszeroX/XKeen/commit/55325784e6e091605ff8227896a9a984f3337b5e)) — Dmitry Samokhvalov

---

#### XKeen 2.0.1 Beta (время сборки: 2026-07-26 14:01:17 MSK)

Сборка из [`f8e5f6f`](https://github.com/jameszeroX/XKeen/commit/f8e5f6fa04cc859b47479d508752a7cee65c2d7a).

Скачать: [xkeen.tar.gz](https://github.com/jameszeroX/XKeen/raw/434af49098f2361a41894be1e6ffc4771567e792/test/xkeen.tar.gz)

Изменения с прошлой сборки: [`88c0290...f8e5f6f`](https://github.com/jameszeroX/XKeen/compare/88c02909d19d5336af0254c2d0d90f575e47ca11...f8e5f6fa04cc859b47479d508752a7cee65c2d7a).

###### Коммиты

- fix(balancer): возвращать код операции из xkeen -sb ([`412504b`](https://github.com/jameszeroX/XKeen/commit/412504b9c1ec10c67af56d11b141a48b6fac2fc7)) — Vladislav Tupikin
- fix(balancer): не включать повторно уже включённую балансировку ([`f8e5f6f`](https://github.com/jameszeroX/XKeen/commit/f8e5f6fa04cc859b47479d508752a7cee65c2d7a)) — Vladislav Tupikin

---

#### XKeen 2.0.1 Beta (время сборки: 2026-07-25 09:58:44 MSK)

Сборка из [`b6557b2`](https://github.com/jameszeroX/XKeen/commit/b6557b2b5c898b3a9e76ba0a6a3cfa306bd5a221).

Скачать: [xkeen.tar.gz](https://github.com/jameszeroX/XKeen/raw/88c02909d19d5336af0254c2d0d90f575e47ca11/test/xkeen.tar.gz)

Изменения с прошлой сборки: [`2b5b352...b6557b2`](https://github.com/jameszeroX/XKeen/compare/2b5b352ec219094e9ea739d85eae8188c5e4e8a8...b6557b2b5c898b3a9e76ba0a6a3cfa306bd5a221).

###### Коммиты

- fix(balancer): корректная «текущая нода», опциональный лог и запись без порчи xkeen.json ([`97e0efe`](https://github.com/jameszeroX/XKeen/commit/97e0efe97bccdeffc33e915b853507c6f13d403f)) — Vladislav Tupikin
- fix(json): вырезать комментарии разбором состоянием, а не регуляркой ([`3ccb7f6`](https://github.com/jameszeroX/XKeen/commit/3ccb7f62002f59c3567d139cdafc051817b755ff)) — Vladislav Tupikin
- fix(balancer): убрать deprecated "type": "field" из правил роутинга ([`60b69a9`](https://github.com/jameszeroX/XKeen/commit/60b69a9943644cedfe8e5c12f2aff9234140ba9c)) — Vladislav Tupikin
- fix(balancer): писать блок speed_balancer читаемым, а не одной строкой ([`7ef0327`](https://github.com/jameszeroX/XKeen/commit/7ef0327f1eaf78dc269af523681e8b564d3920b7)) — Vladislav Tupikin
- fix(balancer): не предлагать настройку api при остановленном Xray ([`b6557b2`](https://github.com/jameszeroX/XKeen/commit/b6557b2b5c898b3a9e76ba0a6a3cfa306bd5a221)) — Vladislav Tupikin

---

#### XKeen 2.0.1 Beta (время сборки: 2026-07-22 09:20:09 MSK)

Сборка из [`45d9441`](https://github.com/jameszeroX/XKeen/commit/45d94418e5a5c0279c4d9b160cdb273f0330ef98).

Скачать: [xkeen.tar.gz](https://github.com/jameszeroX/XKeen/raw/2b5b352ec219094e9ea739d85eae8188c5e4e8a8/test/xkeen.tar.gz)

Изменения с прошлой сборки: [`6c070e4...45d9441`](https://github.com/jameszeroX/XKeen/compare/6c070e42129c1b82713caaf1fe0a85f1a7e706b9...45d94418e5a5c0279c4d9b160cdb273f0330ef98).

###### Коммиты

- feat: add RCI token support for KeeneticOS 5.2 compatibility ([`45d9441`](https://github.com/jameszeroX/XKeen/commit/45d94418e5a5c0279c4d9b160cdb273f0330ef98)) — jameszeroX

---

#### XKeen 2.0.1 Beta (время сборки: 2026-07-21 21:12:07 MSK)

Сборка из [`c6eb360`](https://github.com/jameszeroX/XKeen/commit/c6eb360744c043453ca60ae468abdd9455b27641).

Скачать: [xkeen.tar.gz](https://github.com/jameszeroX/XKeen/raw/6c070e42129c1b82713caaf1fe0a85f1a7e706b9/test/xkeen.tar.gz)

Изменения с прошлой сборки: [`85b1c4a...c6eb360`](https://github.com/jameszeroX/XKeen/compare/85b1c4a1d5dd72b8491d831879de4e85f55cf2a2...c6eb360744c043453ca60ae468abdd9455b27641).

###### Коммиты

- fix(balancer): не зацикливать меню -sb без TTY ([`c6eb360`](https://github.com/jameszeroX/XKeen/commit/c6eb360744c043453ca60ae468abdd9455b27641)) — Vladislav Tupikin

---

#### XKeen 2.0.1 Beta (время сборки: 2026-07-21 19:47:38 MSK)

Сборка из [`e857567`](https://github.com/jameszeroX/XKeen/commit/e8575673f5e5b3f026ef2d630f1ecfe7d3300088).

Скачать: [xkeen.tar.gz](https://github.com/jameszeroX/XKeen/raw/85b1c4a1d5dd72b8491d831879de4e85f55cf2a2/test/xkeen.tar.gz)

Изменения с прошлой сборки: [`f0f8e9d...e857567`](https://github.com/jameszeroX/XKeen/compare/f0f8e9dea12ee825979391c541df572ad5e0b912...e8575673f5e5b3f026ef2d630f1ecfe7d3300088).

###### Коммиты

- feat: балансировка outbound по фактической скорости (xkeen -sb) ([`540e34d`](https://github.com/jameszeroX/XKeen/commit/540e34dcdfde3755aab6a52f18e53662f9c970a7)) — Vladislav Tupikin
- fix(balancer): добавить shift в диспетчере -sb ([`dee2219`](https://github.com/jameszeroX/XKeen/commit/dee2219f215ea39c5a178cf103e7e33ff814e221)) — Vladislav Tupikin
- feat(balancer): переопределяемые имена файлов конфигурации Xray ([`de19280`](https://github.com/jameszeroX/XKeen/commit/de19280953e1446ef5431eba6073bd2effca25e0)) — Vladislav Tupikin
- docs(balancer): оговорка про один балансировщик и поведение api-правила ([`e857567`](https://github.com/jameszeroX/XKeen/commit/e8575673f5e5b3f026ef2d630f1ecfe7d3300088)) — Vladislav Tupikin

---

#### XKeen 2.0.1 Beta (время сборки: 2026-07-20 13:59:18 MSK)

Сборка из [`420cb54`](https://github.com/jameszeroX/XKeen/commit/420cb543f5fa985789a8abd7e34ca1fcb95841bb).

Скачать: [xkeen.tar.gz](https://github.com/jameszeroX/XKeen/raw/f0f8e9dea12ee825979391c541df572ad5e0b912/test/xkeen.tar.gz)

Изменения с прошлой сборки: [`5fa4bea...420cb54`](https://github.com/jameszeroX/XKeen/compare/5fa4beaaae36d8e365dd297709793ae6cd38cec6...420cb543f5fa985789a8abd7e34ca1fcb95841bb).

###### Коммиты

- fix: temporary workaround for KeeneticOS 5.2 ([`420cb54`](https://github.com/jameszeroX/XKeen/commit/420cb543f5fa985789a8abd7e34ca1fcb95841bb)) — jameszeroX

---

#### XKeen 2.0.1 Beta (время сборки: 2026-07-20 13:50:40 MSK)

Сборка из [`af58cb6`](https://github.com/jameszeroX/XKeen/commit/af58cb654185b5f4e67c7ed0ed8e2e994fddd72a).

Скачать: [xkeen.tar.gz](https://github.com/jameszeroX/XKeen/raw/5fa4beaaae36d8e365dd297709793ae6cd38cec6/test/xkeen.tar.gz)

Изменения с прошлой сборки: [`4532c27...af58cb6`](https://github.com/jameszeroX/XKeen/compare/4532c27c7ff6b90324a06197d0880469039b2ba3...af58cb654185b5f4e67c7ed0ed8e2e994fddd72a).

###### Коммиты

- fix: temporary workaround for KeeneticOS 5.2 ([`af58cb6`](https://github.com/jameszeroX/XKeen/commit/af58cb654185b5f4e67c7ed0ed8e2e994fddd72a)) — jameszeroX

---

#### XKeen 2.0.1 Beta (время сборки: 2026-07-20 08:39:50 MSK)

Сборка из [`45a0e92`](https://github.com/jameszeroX/XKeen/commit/45a0e928a5a51451e25a5d831e5eeceb5d56bfce).

Скачать: [xkeen.tar.gz](https://github.com/jameszeroX/XKeen/raw/4532c27c7ff6b90324a06197d0880469039b2ba3/test/xkeen.tar.gz)

Изменения с прошлой сборки: [`8e36df8...45a0e92`](https://github.com/jameszeroX/XKeen/compare/8e36df81ca6c3bf254a354c562c417bf9c428524...45a0e928a5a51451e25a5d831e5eeceb5d56bfce).

###### Коммиты

- fix: capture curl exit code instead of awk's in curl_with_timeout ([`45a0e92`](https://github.com/jameszeroX/XKeen/commit/45a0e928a5a51451e25a5d831e5eeceb5d56bfce)) — Vladislav Tupikin

---

#### XKeen 2.0.1 Beta (время сборки: 2026-07-18 13:44:11 MSK)

Сборка из [`6ef1ff6`](https://github.com/jameszeroX/XKeen/commit/6ef1ff6b7aeef03dc8efb4f4e2040fb443c2d15e).

Скачать: [xkeen.tar.gz](https://github.com/jameszeroX/XKeen/raw/8e36df81ca6c3bf254a354c562c417bf9c428524/test/xkeen.tar.gz)

Изменения с прошлой сборки: [`dd6b44a...6ef1ff6`](https://github.com/jameszeroX/XKeen/compare/dd6b44a2b4ef0122f940bde9f5b7924e2939da8b...6ef1ff6b7aeef03dc8efb4f4e2040fb443c2d15e).

###### Коммиты

- fix: remove obsolete variable `status_file` ([`6ef1ff6`](https://github.com/jameszeroX/XKeen/commit/6ef1ff6b7aeef03dc8efb4f4e2040fb443c2d15e)) — jameszeroX

---

#### XKeen 2.0.1 Beta (время сборки: 2026-07-18 08:54:32 MSK)

Сборка из [`5a2c24b`](https://github.com/jameszeroX/XKeen/commit/5a2c24b5004c8db90b403401f2194baef4765834).

Скачать: [xkeen.tar.gz](https://github.com/jameszeroX/XKeen/raw/dd6b44a2b4ef0122f940bde9f5b7924e2939da8b/test/xkeen.tar.gz)

Изменения с прошлой сборки: [`0f0f7bb...5a2c24b`](https://github.com/jameszeroX/XKeen/compare/0f0f7bb3e5793cc8fd027b790665c74cad4ee3c6...5a2c24b5004c8db90b403401f2194baef4765834).

###### Коммиты

- refactor: integrate arch detection, remove cpu script ([`5a2c24b`](https://github.com/jameszeroX/XKeen/commit/5a2c24b5004c8db90b403401f2194baef4765834)) — jameszeroX

---

#### XKeen 2.0.1 Beta (время сборки: 2026-07-17 15:48:49 MSK)

Сборка из [`c0b6d1a`](https://github.com/jameszeroX/XKeen/commit/c0b6d1aa87c69be152e9e1f5123c5a46a2f37333).

Скачать: [xkeen.tar.gz](https://github.com/jameszeroX/XKeen/raw/0f0f7bb3e5793cc8fd027b790665c74cad4ee3c6/test/xkeen.tar.gz)

Изменения с прошлой сборки: [`308db2c...c0b6d1a`](https://github.com/jameszeroX/XKeen/compare/308db2c8910e328db470f02060a792127841814a...c0b6d1aa87c69be152e9e1f5123c5a46a2f37333).

###### Коммиты

- fix(install): revert proxy bypass mark error to warning and disable proxy for Entware ([`c0b6d1a`](https://github.com/jameszeroX/XKeen/commit/c0b6d1aa87c69be152e9e1f5123c5a46a2f37333)) — jameszeroX

---

#### XKeen 2.0.1 Beta (время сборки: 2026-07-17 14:22:41 MSK)

Сборка из [`8ba53d2`](https://github.com/jameszeroX/XKeen/commit/8ba53d28e0f5e9f040a8f845589aea1115d08631).

Скачать: [xkeen.tar.gz](https://github.com/jameszeroX/XKeen/raw/308db2c8910e328db470f02060a792127841814a/test/xkeen.tar.gz)

Изменения с прошлой сборки: [`6b2e1a9...8ba53d2`](https://github.com/jameszeroX/XKeen/compare/6b2e1a90e64c1f071d90eccdf98fed7e69d8a60b...8ba53d28e0f5e9f040a8f845589aea1115d08631).

###### Коммиты

- fix: upgrade proxy bypass mark warning to error with safety abort ([`8ba53d2`](https://github.com/jameszeroX/XKeen/commit/8ba53d28e0f5e9f040a8f845589aea1115d08631)) — jameszeroX

---

#### XKeen 2.0.1 Beta (время сборки: 2026-07-17 13:54:43 MSK)

Сборка из [`a93de4b`](https://github.com/jameszeroX/XKeen/commit/a93de4b5d0d21e2329326b3e159cc8a7f284d24d).

Скачать: [xkeen.tar.gz](https://github.com/jameszeroX/XKeen/raw/6b2e1a90e64c1f071d90eccdf98fed7e69d8a60b/test/xkeen.tar.gz)

Изменения с прошлой сборки: [`657d107...a93de4b`](https://github.com/jameszeroX/XKeen/compare/657d107681e7ce89eda82f36a5d698198b09eb1b...a93de4b5d0d21e2329326b3e159cc8a7f284d24d).

###### Коммиты

- fix: allow traceroute in outbound chain when `proxy_router` is `on` ([`a93de4b`](https://github.com/jameszeroX/XKeen/commit/a93de4b5d0d21e2329326b3e159cc8a7f284d24d)) — jameszeroX

---

#### XKeen 2.0.1 Beta (время сборки: 2026-07-17 09:20:09 MSK)

Сборка из [`0d59ba2`](https://github.com/jameszeroX/XKeen/commit/0d59ba2fa20c8e1ed68f3f9cc3c2bc3e322af53e).

Скачать: [xkeen.tar.gz](https://github.com/jameszeroX/XKeen/raw/657d107681e7ce89eda82f36a5d698198b09eb1b/test/xkeen.tar.gz)

Изменения с прошлой сборки: [`174af1e...0d59ba2`](https://github.com/jameszeroX/XKeen/compare/174af1e08193d18449c1a630c2630fd40148db0d...0d59ba2fa20c8e1ed68f3f9cc3c2bc3e322af53e).

###### Коммиты

- feat(install): add custom proxy support from config file ([`0d59ba2`](https://github.com/jameszeroX/XKeen/commit/0d59ba2fa20c8e1ed68f3f9cc3c2bc3e322af53e)) — jameszeroX

---

#### XKeen 2.0.1 Beta (время сборки: 2026-07-16 18:16:57 MSK)

Сборка из [`5b8383e`](https://github.com/jameszeroX/XKeen/commit/5b8383ef73b47b5ba0c1d89ef5bb15f1dd5db323).

Скачать: [xkeen.tar.gz](https://github.com/jameszeroX/XKeen/raw/174af1e08193d18449c1a630c2630fd40148db0d/test/xkeen.tar.gz)

Изменения с прошлой сборки: [`78d8080...5b8383e`](https://github.com/jameszeroX/XKeen/compare/78d808017ae3223468ca9f62f0ae4d65a8fdc058...5b8383ef73b47b5ba0c1d89ef5bb15f1dd5db323).

###### Коммиты

- feat: set GOMEMLIMIT for mihomo based on device RAM ([`5b8383e`](https://github.com/jameszeroX/XKeen/commit/5b8383ef73b47b5ba0c1d89ef5bb15f1dd5db323)) — Dmitry Samokhvalov

---

#### XKeen 2.0.1 Beta (время сборки: 2026-07-16 18:13:53 MSK)

Сборка из [`41d540b`](https://github.com/jameszeroX/XKeen/commit/41d540b1de06820d271059b249da9d74e684644a).

Скачать: [xkeen.tar.gz](https://github.com/jameszeroX/XKeen/raw/78d808017ae3223468ca9f62f0ae4d65a8fdc058/test/xkeen.tar.gz)

Изменения с прошлой сборки: [`6d1630f...41d540b`](https://github.com/jameszeroX/XKeen/compare/6d1630ffaab59932731c8e96538ac566474dcc0b...41d540b1de06820d271059b249da9d74e684644a).

###### Коммиты

- fix: log and retry failed iptables-restore instead of swallowing errors ([`41d540b`](https://github.com/jameszeroX/XKeen/commit/41d540b1de06820d271059b249da9d74e684644a)) — Dmitry Samokhvalov

---

#### XKeen 2.0.1 Beta (время сборки: 2026-07-16 18:07:50 MSK)

Сборка из [`2850df4`](https://github.com/jameszeroX/XKeen/commit/2850df4b68578bedc10945a9c0bd4c4b243ab6c8).

Скачать: [xkeen.tar.gz](https://github.com/jameszeroX/XKeen/raw/6d1630ffaab59932731c8e96538ac566474dcc0b/test/xkeen.tar.gz)

Изменения с прошлой сборки: [`aaded7c...2850df4`](https://github.com/jameszeroX/XKeen/compare/aaded7c78addffea93254ab27758012e8f522ab1...2850df4b68578bedc10945a9c0bd4c4b243ab6c8).

###### Коммиты

- perf: cache netfilter rule blobs between hook runs ([`2850df4`](https://github.com/jameszeroX/XKeen/commit/2850df4b68578bedc10945a9c0bd4c4b243ab6c8)) — Dmitry Samokhvalov

---

#### XKeen 2.0.1 Beta (время сборки: 2026-07-16 18:07:24 MSK)

Сборка из [`ac85169`](https://github.com/jameszeroX/XKeen/commit/ac8516987e05c231a0a07b006dd37b7df8254f34).

Скачать: [xkeen.tar.gz](https://github.com/jameszeroX/XKeen/raw/aaded7c78addffea93254ab27758012e8f522ab1/test/xkeen.tar.gz)

Изменения с прошлой сборки: [`b7ee5ef...ac85169`](https://github.com/jameszeroX/XKeen/compare/b7ee5ef3c4008370cfc0f135da8f47326f0dea21...ac8516987e05c231a0a07b006dd37b7df8254f34).

###### Коммиты

- fix: serialize concurrent netfilter.d hook invocations ([`ac85169`](https://github.com/jameszeroX/XKeen/commit/ac8516987e05c231a0a07b006dd37b7df8254f34)) — Dmitry Samokhvalov

---

#### XKeen 2.0.1 Beta (время сборки: 2026-07-16 09:48:14 MSK)

Сборка из [`96521e3`](https://github.com/jameszeroX/XKeen/commit/96521e3eedda2fe4fbc7e9aed9d55a09c60e3d1a).

Скачать: [xkeen.tar.gz](https://github.com/jameszeroX/XKeen/raw/b7ee5ef3c4008370cfc0f135da8f47326f0dea21/test/xkeen.tar.gz)

Изменения с прошлой сборки: [`3644f83...96521e3`](https://github.com/jameszeroX/XKeen/compare/3644f83833135c73efe6ccc06c741658551cfc0f...96521e3eedda2fe4fbc7e9aed9d55a09c60e3d1a).

###### Коммиты

- fix(diagnostic): mask sensitive data in xkeen.json ([`96521e3`](https://github.com/jameszeroX/XKeen/commit/96521e3eedda2fe4fbc7e9aed9d55a09c60e3d1a)) — jameszeroX

---

#### XKeen 2.0.1 Beta (время сборки: 2026-07-16 09:41:58 MSK)

Сборка из [`e0fb9ee`](https://github.com/jameszeroX/XKeen/commit/e0fb9ee4b89dee3528e110232be77baadf4076ac).

Скачать: [xkeen.tar.gz](https://github.com/jameszeroX/XKeen/raw/3644f83833135c73efe6ccc06c741658551cfc0f/test/xkeen.tar.gz)

Изменения с прошлой сборки: [`e58db6f...e0fb9ee`](https://github.com/jameszeroX/XKeen/compare/e58db6f68a1465f882579593904662abb42448b8...e0fb9ee4b89dee3528e110232be77baadf4076ac).

###### Коммиты

- fix: shrink TProxy outage window on NDM netfilter rewrite (DHCP renew) ([`e0fb9ee`](https://github.com/jameszeroX/XKeen/commit/e0fb9ee4b89dee3528e110232be77baadf4076ac)) — Dmitry Samokhvalov

---

#### XKeen 2.0.1 Beta (время сборки: 2026-07-15 21:11:27 MSK)

Сборка из [`893c1ea`](https://github.com/jameszeroX/XKeen/commit/893c1ea98d9cc40ff1b3395df6b81dd2fb67df84).

Скачать: [xkeen.tar.gz](https://github.com/jameszeroX/XKeen/raw/e58db6f68a1465f882579593904662abb42448b8/test/xkeen.tar.gz)

Изменения с прошлой сборки: [`3edb474...893c1ea`](https://github.com/jameszeroX/XKeen/compare/3edb474e59f61c99ae693065c8316e061843bf0e...893c1ea98d9cc40ff1b3395df6b81dd2fb67df84).

###### Коммиты

- docs: update command descriptions ([`893c1ea`](https://github.com/jameszeroX/XKeen/commit/893c1ea98d9cc40ff1b3395df6b81dd2fb67df84)) — jameszeroX

---

#### XKeen 2.0.1 Beta (время сборки: 2026-07-14 09:35:26 MSK)

Сборка из [`f40dfe2`](https://github.com/jameszeroX/XKeen/commit/f40dfe23f1c84c50ca2a37ca77819f6db8b1790e).

Скачать: [xkeen.tar.gz](https://github.com/jameszeroX/XKeen/raw/3edb474e59f61c99ae693065c8316e061843bf0e/test/xkeen.tar.gz)

Изменения с прошлой сборки: [`5adf4c7...f40dfe2`](https://github.com/jameszeroX/XKeen/compare/5adf4c73698a58bde6543bbd95426d7543ee5c3d...f40dfe23f1c84c50ca2a37ca77819f6db8b1790e).

###### Коммиты

- feat: add JSON comment stripping and improve error handling ([`f40dfe2`](https://github.com/jameszeroX/XKeen/commit/f40dfe23f1c84c50ca2a37ca77819f6db8b1790e)) — jameszeroX

---

#### XKeen 2.0.1 Beta (время сборки: 2026-07-13 22:01:44 MSK)

Сборка из [`487284a`](https://github.com/jameszeroX/XKeen/commit/487284a39554b1e99052faf0bbdf0e47c4806073).

Скачать: [xkeen.tar.gz](https://github.com/jameszeroX/XKeen/raw/5adf4c73698a58bde6543bbd95426d7543ee5c3d/test/xkeen.tar.gz)

Изменения с прошлой сборки: [`ea99cdd...487284a`](https://github.com/jameszeroX/XKeen/compare/ea99cdd8a4bef04e7ff07b75d1cea6b43eff45f6...487284a39554b1e99052faf0bbdf0e47c4806073).

###### Коммиты

- Update 00_fetch_with_mirrors.sh ([`487284a`](https://github.com/jameszeroX/XKeen/commit/487284a39554b1e99052faf0bbdf0e47c4806073)) — jameszeroX

---

#### XKeen 2.0.1 Beta (время сборки: 2026-07-13 21:07:17 MSK)

Сборка из [`8cc85dd`](https://github.com/jameszeroX/XKeen/commit/8cc85dd5051675694e539a6ec0ec9436e3675495).

Скачать: [xkeen.tar.gz](https://github.com/jameszeroX/XKeen/raw/ea99cdd8a4bef04e7ff07b75d1cea6b43eff45f6/test/xkeen.tar.gz)

Изменения с прошлой сборки: [`362829e...8cc85dd`](https://github.com/jameszeroX/XKeen/compare/362829e55a782df1001e19bdeb63c1cd4b5d4946...8cc85dd5051675694e539a6ec0ec9436e3675495).

###### Коммиты

- Update 00_fetch_with_mirrors.sh ([`8cc85dd`](https://github.com/jameszeroX/XKeen/commit/8cc85dd5051675694e539a6ec0ec9436e3675495)) — jameszeroX

---

#### XKeen 2.0.1 Beta (время сборки: 2026-07-13 08:05:50 MSK)

Сборка из [`396b8bb`](https://github.com/jameszeroX/XKeen/commit/396b8bbfbf49e120540dcd03140b521ae06b1a36).

Скачать: [xkeen.tar.gz](https://github.com/jameszeroX/XKeen/raw/362829e55a782df1001e19bdeb63c1cd4b5d4946/test/xkeen.tar.gz)

Изменения с прошлой сборки: [`7d5fffe...396b8bb`](https://github.com/jameszeroX/XKeen/compare/7d5fffeb958e4f51ff0bfcdf87a07fa7ba0485e4...396b8bbfbf49e120540dcd03140b521ae06b1a36).

###### Коммиты

- feat: add user geofile update and simplify yq usage ([`396b8bb`](https://github.com/jameszeroX/XKeen/commit/396b8bbfbf49e120540dcd03140b521ae06b1a36)) — jameszeroX

---

#### XKeen 2.0.1 Beta (время сборки: 2026-07-10 08:25:37 MSK)

Сборка из [`a519098`](https://github.com/jameszeroX/XKeen/commit/a51909832a03c6b8fe8d46ff97ebb4883f1f9bba).

Скачать: [xkeen.tar.gz](https://github.com/jameszeroX/XKeen/raw/7d5fffeb958e4f51ff0bfcdf87a07fa7ba0485e4/test/xkeen.tar.gz)

Изменения с прошлой сборки: [`3d407dc...a519098`](https://github.com/jameszeroX/XKeen/compare/3d407dc83535eb9ed02b8f3365c9203b7f2a5e4b...a51909832a03c6b8fe8d46ff97ebb4883f1f9bba).

###### Коммиты

- minor UI fixes and wiki update ([`a519098`](https://github.com/jameszeroX/XKeen/commit/a51909832a03c6b8fe8d46ff97ebb4883f1f9bba)) — jameszeroX

---

#### XKeen 2.0.1 Beta (время сборки: 2026-07-09 12:44:01 MSK)

Сборка из [`e775a49`](https://github.com/jameszeroX/XKeen/commit/e775a49d6a746f4da230a5af324c95b9a5dcde2f).

Скачать: [xkeen.tar.gz](https://github.com/jameszeroX/XKeen/raw/3d407dc83535eb9ed02b8f3365c9203b7f2a5e4b/test/xkeen.tar.gz)

Изменения с прошлой сборки: [`859d38d...e775a49`](https://github.com/jameszeroX/XKeen/compare/859d38d29b9a2c07d38637e4a1ce2fc9c57fa4f3...e775a49d6a746f4da230a5af324c95b9a5dcde2f).

###### Коммиты

- fix: add iptables rule to skip INVALID conntrack state ([`e775a49`](https://github.com/jameszeroX/XKeen/commit/e775a49d6a746f4da230a5af324c95b9a5dcde2f)) — jameszeroX

---

#### XKeen 2.0.1 Beta (время сборки: 2026-07-08 08:42:56 MSK)

Сборка из [`f07141f`](https://github.com/jameszeroX/XKeen/commit/f07141f95e6f4314893e472adae8e343caf2a6e1).

Скачать: [xkeen.tar.gz](https://github.com/jameszeroX/XKeen/raw/859d38d29b9a2c07d38637e4a1ce2fc9c57fa4f3/test/xkeen.tar.gz)

Изменения с прошлой сборки: [`9816df1...f07141f`](https://github.com/jameszeroX/XKeen/compare/9816df1f0a26543ffa381158510e02ca934c4ea4...f07141f95e6f4314893e472adae8e343caf2a6e1).

###### Коммиты

- fix: minor UI fixes ([`f07141f`](https://github.com/jameszeroX/XKeen/commit/f07141f95e6f4314893e472adae8e343caf2a6e1)) — jameszeroX

---

#### XKeen 2.0.1 Beta (время сборки: 2026-07-07 21:00:19 MSK)

Сборка из [`d47b994`](https://github.com/jameszeroX/XKeen/commit/d47b9948f21aa4fa246fd020319adef7a439a1f3).

Скачать: [xkeen.tar.gz](https://github.com/jameszeroX/XKeen/raw/9816df1f0a26543ffa381158510e02ca934c4ea4/test/xkeen.tar.gz)

Изменения с прошлой сборки: [`4de05d6...d47b994`](https://github.com/jameszeroX/XKeen/compare/4de05d6b668a65728f415ba12815eb7229d52f48...d47b9948f21aa4fa246fd020319adef7a439a1f3).

###### Коммиты

- fix: conditionally keep old geo file on update failure ([`d47b994`](https://github.com/jameszeroX/XKeen/commit/d47b9948f21aa4fa246fd020319adef7a439a1f3)) — jameszeroX

---

#### XKeen 2.0.1 Beta (время сборки: 2026-07-06 08:59:55 MSK)

Сборка из [`ac499b4`](https://github.com/jameszeroX/XKeen/commit/ac499b4f9fc029660eb7f5d170224fb67cda124f).

Скачать: [xkeen.tar.gz](https://github.com/jameszeroX/XKeen/raw/4de05d6b668a65728f415ba12815eb7229d52f48/test/xkeen.tar.gz)

Изменения с прошлой сборки: [`6f4ce11...ac499b4`](https://github.com/jameszeroX/XKeen/compare/6f4ce11c3026188fcc4c564fc41a6ffafe38461f...ac499b4f9fc029660eb7f5d170224fb67cda124f).

###### Коммиты

- feat: support JSON comments in xkeen.json validation and parsing ([`ac499b4`](https://github.com/jameszeroX/XKeen/commit/ac499b4f9fc029660eb7f5d170224fb67cda124f)) — jameszeroX

---

#### XKeen 2.0.1 Beta (время сборки: 2026-07-04 12:58:49 MSK)

Сборка из [`d7c8086`](https://github.com/jameszeroX/XKeen/commit/d7c808601da5f671d8db3096262031ab0fdd5780).

Скачать: [xkeen.tar.gz](https://github.com/jameszeroX/XKeen/raw/6f4ce11c3026188fcc4c564fc41a6ffafe38461f/test/xkeen.tar.gz)

Изменения с прошлой сборки: [`96447eb...d7c8086`](https://github.com/jameszeroX/XKeen/compare/96447ebe4d6bea16b337cc22658a7c3b444db8e7...d7c808601da5f671d8db3096262031ab0fdd5780).

###### Коммиты

- Update 01_tests_system.sh ([`d7c8086`](https://github.com/jameszeroX/XKeen/commit/d7c808601da5f671d8db3096262031ab0fdd5780)) — jameszeroX

---

#### XKeen 2.0.1 Beta (время сборки: 2026-07-04 10:10:47 MSK)

Сборка из [`f90cfdc`](https://github.com/jameszeroX/XKeen/commit/f90cfdc5dadcc3c310c6ce119c35b19ea0a01c9d).

Скачать: [xkeen.tar.gz](https://github.com/jameszeroX/XKeen/raw/96447ebe4d6bea16b337cc22658a7c3b444db8e7/test/xkeen.tar.gz)

Изменения с прошлой сборки: [`11c868a...f90cfdc`](https://github.com/jameszeroX/XKeen/compare/11c868a2bc71080e89f4afc7a713e69cac5b078d...f90cfdc5dadcc3c310c6ce119c35b19ea0a01c9d).

###### Коммиты

- fix: add dns outbound from mark validation in Xray config ([`f90cfdc`](https://github.com/jameszeroX/XKeen/commit/f90cfdc5dadcc3c310c6ce119c35b19ea0a01c9d)) — jameszeroX

---

#### XKeen 2.0.1 Beta (время сборки: 2026-07-03 21:26:09 MSK)

Сборка из [`ed0fabb`](https://github.com/jameszeroX/XKeen/commit/ed0fabb5132ca32f665517ab3313619a35e95c50).

Скачать: [xkeen.tar.gz](https://github.com/jameszeroX/XKeen/raw/11c868a2bc71080e89f4afc7a713e69cac5b078d/test/xkeen.tar.gz)

Изменения с прошлой сборки: [`162ca44...ed0fabb`](https://github.com/jameszeroX/XKeen/compare/162ca44116529da3e1eb62f9744aeaa71e9f6752...ed0fabb5132ca32f665517ab3313619a35e95c50).

###### Коммиты

- feat: add dns proxying to the policy xkeen_full and dscp 61 ([`ed0fabb`](https://github.com/jameszeroX/XKeen/commit/ed0fabb5132ca32f665517ab3313619a35e95c50)) — jameszeroX

---

#### XKeen 2.0.1 Beta (время сборки: 2026-07-03 18:10:44 MSK)

Сборка из [`22df807`](https://github.com/jameszeroX/XKeen/commit/22df807f4c5b3efec82036539d85b6ee1c8313fe).

Скачать: [xkeen.tar.gz](https://github.com/jameszeroX/XKeen/raw/162ca44116529da3e1eb62f9744aeaa71e9f6752/test/xkeen.tar.gz)

Изменения с прошлой сборки: [`81c0434...22df807`](https://github.com/jameszeroX/XKeen/compare/81c0434a672a15509d8c5fdb9107b90310d77b3d...22df807f4c5b3efec82036539d85b6ee1c8313fe).

###### Коммиты

- refactor: rename dscp-force-proxy tags to force-proxy ([`22df807`](https://github.com/jameszeroX/XKeen/commit/22df807f4c5b3efec82036539d85b6ee1c8313fe)) — jameszeroX

---

#### XKeen 2.0.1 Beta (время сборки: 2026-07-03 13:46:56 MSK)

Сборка из [`b7c7fed`](https://github.com/jameszeroX/XKeen/commit/b7c7fed2fae4f6ba2cab8675f97d7f23e376a444).

Скачать: [xkeen.tar.gz](https://github.com/jameszeroX/XKeen/raw/81c0434a672a15509d8c5fdb9107b90310d77b3d/test/xkeen.tar.gz)

Изменения с прошлой сборки: [`1e35e0e...b7c7fed`](https://github.com/jameszeroX/XKeen/compare/1e35e0efe7922b1928ded1de7a7e6faa973815fd...b7c7fed2fae4f6ba2cab8675f97d7f23e376a444).

###### Коммиты

- Update 04_register_init.sh ([`b7c7fed`](https://github.com/jameszeroX/XKeen/commit/b7c7fed2fae4f6ba2cab8675f97d7f23e376a444)) — jameszeroX

---

#### XKeen 2.0.1 Beta (время сборки: 2026-07-03 09:41:08 MSK)

Сборка из [`a889bf3`](https://github.com/jameszeroX/XKeen/commit/a889bf33f00e150f2e295c3d2d27cd4748db64e0).

Скачать: [xkeen.tar.gz](https://github.com/jameszeroX/XKeen/raw/1e35e0efe7922b1928ded1de7a7e6faa973815fd/test/xkeen.tar.gz)

Изменения с прошлой сборки: [`5a9a5df...a889bf3`](https://github.com/jameszeroX/XKeen/compare/5a9a5dfb9ef5dd4589dcebdf0d1b6673dddc650b...a889bf33f00e150f2e295c3d2d27cd4748db64e0).

###### Коммиты

- feat: add xkeen_full policy and improve force-proxy handling ([`a889bf3`](https://github.com/jameszeroX/XKeen/commit/a889bf33f00e150f2e295c3d2d27cd4748db64e0)) — jameszeroX

---

#### XKeen 2.0.1 Beta (время сборки: 2026-06-30 18:16:50 MSK)

Сборка из [`06026ff`](https://github.com/jameszeroX/XKeen/commit/06026ff2298f24f1113d393e96692894d8fe385c).

Скачать: [xkeen.tar.gz](https://github.com/jameszeroX/XKeen/raw/5a9a5dfb9ef5dd4589dcebdf0d1b6673dddc650b/test/xkeen.tar.gz)

Изменения с прошлой сборки: [`847a93b...06026ff`](https://github.com/jameszeroX/XKeen/compare/847a93b79664e6caab74433fab86a6d4db95d4e5...06026ff2298f24f1113d393e96692894d8fe385c).

###### Коммиты

- Update 03_info_xkeen.sh ([`06026ff`](https://github.com/jameszeroX/XKeen/commit/06026ff2298f24f1113d393e96692894d8fe385c)) — jameszeroX

---

#### XKeen 2.0.1 Beta (время сборки: 2026-06-30 18:14:17 MSK)

Сборка из [`6700d1f`](https://github.com/jameszeroX/XKeen/commit/6700d1f11c91961b7e692e29317eeddb0bb5e86e).

Скачать: [xkeen.tar.gz](https://github.com/jameszeroX/XKeen/raw/847a93b79664e6caab74433fab86a6d4db95d4e5/test/xkeen.tar.gz)

Изменения с прошлой сборки: [`2499a51...6700d1f`](https://github.com/jameszeroX/XKeen/compare/2499a51aa6c5cf5ce17e85c4b4513156c3acd1bc...6700d1f11c91961b7e692e29317eeddb0bb5e86e).

###### Коммиты

- refactor: improve jq query safety ([`6700d1f`](https://github.com/jameszeroX/XKeen/commit/6700d1f11c91961b7e692e29317eeddb0bb5e86e)) — jameszeroX

---

#### XKeen 2.0.1 Beta (время сборки: 2026-06-30 14:05:40 MSK)

Сборка из [`9be4591`](https://github.com/jameszeroX/XKeen/commit/9be4591dd0a3c03701ea723ff052192dae33f9c8).

Скачать: [xkeen.tar.gz](https://github.com/jameszeroX/XKeen/raw/2499a51aa6c5cf5ce17e85c4b4513156c3acd1bc/test/xkeen.tar.gz)

Изменения с прошлой сборки: [`674fe39...9be4591`](https://github.com/jameszeroX/XKeen/compare/674fe39d016ba772e26345b8d75c889bf9d9a46b...9be4591dd0a3c03701ea723ff052192dae33f9c8).

###### Коммиты

- feat: add -health flag and add ip-full package ([`9be4591`](https://github.com/jameszeroX/XKeen/commit/9be4591dd0a3c03701ea723ff052192dae33f9c8)) — jameszeroX

---

#### XKeen 2.0.1 Beta (время сборки: 2026-06-30 09:09:44 MSK)

Сборка из [`9e832ea`](https://github.com/jameszeroX/XKeen/commit/9e832ea855108879eec4814a2762054a5f9a0c6c).

Скачать: [xkeen.tar.gz](https://github.com/jameszeroX/XKeen/raw/674fe39d016ba772e26345b8d75c889bf9d9a46b/test/xkeen.tar.gz)

Изменения с прошлой сборки: [`7d8ab29...9e832ea`](https://github.com/jameszeroX/XKeen/compare/7d8ab29745c834d1c83d79416acc4878d86167e4...9e832ea855108879eec4814a2762054a5f9a0c6c).

###### Коммиты

- refactor: move connection tests to system module ([`9e832ea`](https://github.com/jameszeroX/XKeen/commit/9e832ea855108879eec4814a2762054a5f9a0c6c)) — jameszeroX

---

#### XKeen 2.0.1 Beta (время сборки: 2026-06-29 20:51:42 MSK)

Сборка из [`c4d8b43`](https://github.com/jameszeroX/XKeen/commit/c4d8b43e50a42ccf97e32217e8b248922cfa1035).

Скачать: [xkeen.tar.gz](https://github.com/jameszeroX/XKeen/raw/7d8ab29745c834d1c83d79416acc4878d86167e4/test/xkeen.tar.gz)

Изменения с прошлой сборки: [`d97de00...c4d8b43`](https://github.com/jameszeroX/XKeen/compare/d97de0024d0c6abbe878fab5f1f198c221a23b1a...c4d8b43e50a42ccf97e32217e8b248922cfa1035).

###### Коммиты

- refactor: rename test_health_pre, remove sed ([`c4d8b43`](https://github.com/jameszeroX/XKeen/commit/c4d8b43e50a42ccf97e32217e8b248922cfa1035)) — jameszeroX

---

#### XKeen 2.0.1 Beta (время сборки: 2026-06-29 19:36:13 MSK)

Сборка из [`64c0001`](https://github.com/jameszeroX/XKeen/commit/64c00012e9dadddc53456165fff81904b8e5ed15).

Скачать: [xkeen.tar.gz](https://github.com/jameszeroX/XKeen/raw/d97de0024d0c6abbe878fab5f1f198c221a23b1a/test/xkeen.tar.gz)

Изменения с прошлой сборки: [`17166a6...64c0001`](https://github.com/jameszeroX/XKeen/compare/17166a6d12fdfa454aed16855178cc6f95dd7590...64c00012e9dadddc53456165fff81904b8e5ed15).

###### Коммиты

- refactor: move test_health_pre to info_router and add binary checks ([`64c0001`](https://github.com/jameszeroX/XKeen/commit/64c00012e9dadddc53456165fff81904b8e5ed15)) — jameszeroX

---

#### XKeen 2.0.1 Beta (время сборки: 2026-06-29 10:32:18 MSK)

Сборка из [`301f51f`](https://github.com/jameszeroX/XKeen/commit/301f51f43c8de508606c8ac021d97c3994417018).

Скачать: [xkeen.tar.gz](https://github.com/jameszeroX/XKeen/raw/17166a6d12fdfa454aed16855178cc6f95dd7590/test/xkeen.tar.gz)

Изменения с прошлой сборки: [`c0989cd...301f51f`](https://github.com/jameszeroX/XKeen/compare/c0989cd23e4c8aab0abe59212a21292c61c38eb2...301f51f43c8de508606c8ac021d97c3994417018).

###### Коммиты

- feat(install): extend module path search, refactor loading ([`301f51f`](https://github.com/jameszeroX/XKeen/commit/301f51f43c8de508606c8ac021d97c3994417018)) — jameszeroX

---

#### XKeen 2.0.1 Beta (время сборки: 2026-06-28 21:41:02 MSK)

Сборка из [`0408700`](https://github.com/jameszeroX/XKeen/commit/040870051e2d8da694d1cce3e936294d788f9055).

Скачать: [xkeen.tar.gz](https://github.com/jameszeroX/XKeen/raw/c0989cd23e4c8aab0abe59212a21292c61c38eb2/test/xkeen.tar.gz)

Изменения с прошлой сборки: [`8a45348...0408700`](https://github.com/jameszeroX/XKeen/compare/8a45348dfa910c9e3ebc2abd1a92e709ef6a2bbe...040870051e2d8da694d1cce3e936294d788f9055).

###### Коммиты

- feat: add start_verbose option and refactor version display ([`0408700`](https://github.com/jameszeroX/XKeen/commit/040870051e2d8da694d1cce3e936294d788f9055)) — jameszeroX

---

#### XKeen 2.0.1 Beta (время сборки: 2026-06-28 10:16:48 MSK)

Сборка из [`b2662bf`](https://github.com/jameszeroX/XKeen/commit/b2662bf77c274b85251e5f2c9f55f469b122a0b4).

Скачать: [xkeen.tar.gz](https://github.com/jameszeroX/XKeen/raw/8a45348dfa910c9e3ebc2abd1a92e709ef6a2bbe/test/xkeen.tar.gz)

Изменения с прошлой сборки: [`31e20c5...b2662bf`](https://github.com/jameszeroX/XKeen/compare/31e20c531116bb3b84098f3ceb9a64f8f6e2a8bd...b2662bf77c274b85251e5f2c9f55f469b122a0b4).

###### Коммиты

- Fix Mihomo yq validation and pbr codes errors ([`b2662bf`](https://github.com/jameszeroX/XKeen/commit/b2662bf77c274b85251e5f2c9f55f469b122a0b4)) — MichaelDavis

---

#### XKeen 2.0.1 Beta (время сборки: 2026-06-25 13:47:44 MSK)

Сборка из [`fcb2065`](https://github.com/jameszeroX/XKeen/commit/fcb2065d8728524401c1a915d2b7b7dbbdeb41e4).

Скачать: [xkeen.tar.gz](https://github.com/jameszeroX/XKeen/raw/31e20c531116bb3b84098f3ceb9a64f8f6e2a8bd/test/xkeen.tar.gz)

Изменения с прошлой сборки: [`0c12fd4...fcb2065`](https://github.com/jameszeroX/XKeen/compare/0c12fd407eae29059f9f9c240b1404f89d67e56c...fcb2065d8728524401c1a915d2b7b7dbbdeb41e4).

###### Коммиты

- Update 00_fetch_with_mirrors.sh ([`fcb2065`](https://github.com/jameszeroX/XKeen/commit/fcb2065d8728524401c1a915d2b7b7dbbdeb41e4)) — jameszeroX

---

#### XKeen 2.0.1 Beta (время сборки: 2026-06-25 13:29:32 MSK)

Сборка из [`a4c074d`](https://github.com/jameszeroX/XKeen/commit/a4c074d3636bd3a7add9ade0743a8c81ce2db17c).

Скачать: [xkeen.tar.gz](https://github.com/jameszeroX/XKeen/raw/0c12fd407eae29059f9f9c240b1404f89d67e56c/test/xkeen.tar.gz)

Изменения с прошлой сборки: [`6ccbf56...a4c074d`](https://github.com/jameszeroX/XKeen/compare/6ccbf5634feac16fee0da1cd9b60a2f71bee94b7...a4c074d3636bd3a7add9ade0743a8c81ce2db17c).

###### Коммиты

- Refactoring the verification of geofiles ([`a4c074d`](https://github.com/jameszeroX/XKeen/commit/a4c074d3636bd3a7add9ade0743a8c81ce2db17c)) — jameszeroX

---

#### XKeen 2.0.1 Beta (время сборки: 2026-06-24 13:36:30 MSK)

Сборка из [`e18cd43`](https://github.com/jameszeroX/XKeen/commit/e18cd43720e886234334c11c3868adffbbebe915).

Скачать: [xkeen.tar.gz](https://github.com/jameszeroX/XKeen/raw/6ccbf5634feac16fee0da1cd9b60a2f71bee94b7/test/xkeen.tar.gz)

Изменения с прошлой сборки: [`36a4a9e...e18cd43`](https://github.com/jameszeroX/XKeen/compare/36a4a9e65a7ca06ea1c57a74a1fa219c83aeeb3c...e18cd43720e886234334c11c3868adffbbebe915).

###### Коммиты

- Update 08_info_router.sh ([`e18cd43`](https://github.com/jameszeroX/XKeen/commit/e18cd43720e886234334c11c3868adffbbebe915)) — jameszeroX

---

#### XKeen 2.0.1 Beta (время сборки: 2026-06-23 13:41:40 MSK)

Сборка из [`74aa7d1`](https://github.com/jameszeroX/XKeen/commit/74aa7d1970dfaba2e1d1b1f76b1173d34d290ec0).

Скачать: [xkeen.tar.gz](https://github.com/jameszeroX/XKeen/raw/36a4a9e65a7ca06ea1c57a74a1fa219c83aeeb3c/test/xkeen.tar.gz)

Изменения с прошлой сборки: [`48ed7f6...74aa7d1`](https://github.com/jameszeroX/XKeen/compare/48ed7f6682ebbf2181f1a28d6bf4a3a09de8fb6a...74aa7d1970dfaba2e1d1b1f76b1173d34d290ec0).

###### Коммиты

- Update xkeen ([`74aa7d1`](https://github.com/jameszeroX/XKeen/commit/74aa7d1970dfaba2e1d1b1f76b1173d34d290ec0)) — jameszeroX

---

#### XKeen 2.0.1 Beta (время сборки: 2026-06-23 13:32:56 MSK)

Сборка из [`6852e14`](https://github.com/jameszeroX/XKeen/commit/6852e148338acc87bd02df3b29a418ca807dbd64).

Скачать: [xkeen.tar.gz](https://github.com/jameszeroX/XKeen/raw/48ed7f6682ebbf2181f1a28d6bf4a3a09de8fb6a/test/xkeen.tar.gz)

Изменения с прошлой сборки: [`82ad53d...6852e14`](https://github.com/jameszeroX/XKeen/compare/82ad53d8eeafb5c1ce8f4e0b87cf545c8ae3ed30...6852e148338acc87bd02df3b29a418ca807dbd64).

###### Коммиты

- Add DSCP on/off toggle and improve status output ([`6852e14`](https://github.com/jameszeroX/XKeen/commit/6852e148338acc87bd02df3b29a418ca807dbd64)) — jameszeroX

---

#### XKeen 2.0.1 Beta (время сборки: 2026-06-23 11:13:45 MSK)

Сборка из [`d5addce`](https://github.com/jameszeroX/XKeen/commit/d5addcec33f36ef58597e95ea59855c814335c3b).

Скачать: [xkeen.tar.gz](https://github.com/jameszeroX/XKeen/raw/82ad53d8eeafb5c1ce8f4e0b87cf545c8ae3ed30/test/xkeen.tar.gz)

Изменения с прошлой сборки: [`8b315ab...d5addce`](https://github.com/jameszeroX/XKeen/compare/8b315ab4cbed4e0e9130d075705c0ccb8cd86540...d5addcec33f36ef58597e95ea59855c814335c3b).

###### Коммиты

- Update 03_inbounds.json ([`d5addce`](https://github.com/jameszeroX/XKeen/commit/d5addcec33f36ef58597e95ea59855c814335c3b)) — jameszeroX

---

#### XKeen 2.0.1 Beta (время сборки: 2026-06-22 21:19:52 MSK)

Сборка из [`f1debc7`](https://github.com/jameszeroX/XKeen/commit/f1debc76c44ec6424299ac875ca9f36bc49986de).

Скачать: [xkeen.tar.gz](https://github.com/jameszeroX/XKeen/raw/8b315ab4cbed4e0e9130d075705c0ccb8cd86540/test/xkeen.tar.gz)

Изменения с прошлой сборки: [`b903299...f1debc7`](https://github.com/jameszeroX/XKeen/compare/b903299a5ca209dfe7a76273262d543195cd91ad...f1debc76c44ec6424299ac875ca9f36bc49986de).

###### Коммиты

- Remove sniffing from xray inbounds ([`f1debc7`](https://github.com/jameszeroX/XKeen/commit/f1debc76c44ec6424299ac875ca9f36bc49986de)) — jameszeroX

---

#### XKeen 2.0.1 Beta (время сборки: 2026-06-22 07:58:58 MSK)

Сборка из [`df60354`](https://github.com/jameszeroX/XKeen/commit/df60354c99cfc58401dc28eb785276d1edb2668f).

Скачать: [xkeen.tar.gz](https://github.com/jameszeroX/XKeen/raw/b903299a5ca209dfe7a76273262d543195cd91ad/test/xkeen.tar.gz)

Изменения с прошлой сборки: [`a732bcf...df60354`](https://github.com/jameszeroX/XKeen/compare/a732bcfbdebcdddebf42dd8407aa061bbd12a3ff...df60354c99cfc58401dc28eb785276d1edb2668f).

###### Коммиты

- Separate PBR validation from Entware proxy mode ([`7f3c5f7`](https://github.com/jameszeroX/XKeen/commit/7f3c5f79c1325a07cb7558768dff1af8ed435037)) — MichaelDavis

---

#### XKeen 2.0.1 Beta (время сборки: 2026-06-21 11:58:32 MSK)

Сборка из [`91a7749`](https://github.com/jameszeroX/XKeen/commit/91a7749add98e70732815bcdac0517c9e0229982).

Скачать: [xkeen.tar.gz](https://github.com/jameszeroX/XKeen/raw/a732bcfbdebcdddebf42dd8407aa061bbd12a3ff/test/xkeen.tar.gz)

Изменения с прошлой сборки: [`c15f0cd...91a7749`](https://github.com/jameszeroX/XKeen/compare/c15f0cd085cc89edf5d7aca7d3e4bdf148762f62...91a7749add98e70732815bcdac0517c9e0229982).

###### Коммиты

- Support provider-based proxy: docs + loopback fix ([`91a7749`](https://github.com/jameszeroX/XKeen/commit/91a7749add98e70732815bcdac0517c9e0229982)) — jameszeroX

---

#### XKeen 2.0.1 Beta (время сборки: 2026-06-21 11:54:40 MSK)

Сборка из [`7a66e28`](https://github.com/jameszeroX/XKeen/commit/7a66e283da145bbc8a6620207b5ca0757821cc0a).

Скачать: [xkeen.tar.gz](https://github.com/jameszeroX/XKeen/raw/c15f0cd085cc89edf5d7aca7d3e4bdf148762f62/test/xkeen.tar.gz)

Изменения с прошлой сборки: [`8d905a8...7a66e28`](https://github.com/jameszeroX/XKeen/compare/8d905a8c2ab072a6147ae9e2870146bf4065381f...7a66e283da145bbc8a6620207b5ca0757821cc0a).

###### Коммиты

- Allow policy mark for Entware proxy bypass ([`b0f4c51`](https://github.com/jameszeroX/XKeen/commit/b0f4c5197c745c94e0b07ee548ef03654237facc)) — MichaelDavis
- Accept policy routing mark for Mihomo proxy bypass ([`bfe832e`](https://github.com/jameszeroX/XKeen/commit/bfe832ef6ee8a0b1b87e425723b17ce24f221b35)) — MichaelDavis
- Support custom policy marks for Entware bypass ([`5442910`](https://github.com/jameszeroX/XKeen/commit/5442910ce8ca6f9a412ae2ae2fc813122c187b1f)) — MichaelDavis
- Fix routing-mark validation and clarify multiwan mode ([`a6a0e6f`](https://github.com/jameszeroX/XKeen/commit/a6a0e6fbc4f074547ce01a70ecaa015dded641d9)) — MichaelDavis
- Add multiwan policy codes output ([`1bc2aa4`](https://github.com/jameszeroX/XKeen/commit/1bc2aa4fd92c1c68b049b951894c6c7e4ba396bf)) — MichaelDavis
- Rename multiwan command to pbr ([`7a66e28`](https://github.com/jameszeroX/XKeen/commit/7a66e283da145bbc8a6620207b5ca0757821cc0a)) — MichaelDavis

---

#### XKeen 2.0.1 Beta (время сборки: 2026-06-19 08:33:06 MSK)

Сборка из [`d83d5e3`](https://github.com/jameszeroX/XKeen/commit/d83d5e3f4a27f05b48f45d0b7defbd32a1a5afd1).

Скачать: [xkeen.tar.gz](https://github.com/jameszeroX/XKeen/raw/8d905a8c2ab072a6147ae9e2870146bf4065381f/test/xkeen.tar.gz)

Изменения с прошлой сборки: [`20bbd84...d83d5e3`](https://github.com/jameszeroX/XKeen/compare/20bbd849255439666fee71cb5c50525813077a02...d83d5e3f4a27f05b48f45d0b7defbd32a1a5afd1).

###### Коммиты

- Handle 405 and validate Content-Length ([`d83d5e3`](https://github.com/jameszeroX/XKeen/commit/d83d5e3f4a27f05b48f45d0b7defbd32a1a5afd1)) — jameszeroX

---

#### XKeen 2.0.1 Beta (время сборки: 2026-06-18 19:10:54 MSK)

Сборка из [`554e2e5`](https://github.com/jameszeroX/XKeen/commit/554e2e5e6a7a04b2de07f467fc1d45ac53a09762).

Скачать: [xkeen.tar.gz](https://github.com/jameszeroX/XKeen/raw/20bbd849255439666fee71cb5c50525813077a02/test/xkeen.tar.gz)

Изменения с прошлой сборки: [`793aa39...554e2e5`](https://github.com/jameszeroX/XKeen/compare/793aa393f79bc3689cafe8b9a76ab311a910d49f...554e2e5e6a7a04b2de07f467fc1d45ac53a09762).

###### Коммиты

- Refactor _get_expected_size and improve HEAD handling ([`554e2e5`](https://github.com/jameszeroX/XKeen/commit/554e2e5e6a7a04b2de07f467fc1d45ac53a09762)) — jameszeroX

---

#### XKeen 2.0.1 Beta (время сборки: 2026-06-18 17:55:46 MSK)

Сборка из [`9d06183`](https://github.com/jameszeroX/XKeen/commit/9d061834e203bf469df5b738f3ec9ec2b24135a8).

Скачать: [xkeen.tar.gz](https://github.com/jameszeroX/XKeen/raw/793aa393f79bc3689cafe8b9a76ab311a910d49f/test/xkeen.tar.gz)

Изменения с прошлой сборки: [`816f6da...9d06183`](https://github.com/jameszeroX/XKeen/compare/816f6da963f063ad96fba69312b2d095492ff872...9d061834e203bf469df5b738f3ec9ec2b24135a8).

###### Коммиты

- Probe expected file size via mirrors and fallbacks ([`9d06183`](https://github.com/jameszeroX/XKeen/commit/9d061834e203bf469df5b738f3ec9ec2b24135a8)) — jameszeroX

---

#### XKeen 2.0.1 Beta (время сборки: 2026-06-18 11:37:59 MSK)

Сборка из [`7830542`](https://github.com/jameszeroX/XKeen/commit/78305424930af30c59fd0bf8dc2635732a7c9fec).

Скачать: [xkeen.tar.gz](https://github.com/jameszeroX/XKeen/raw/816f6da963f063ad96fba69312b2d095492ff872/test/xkeen.tar.gz)

Изменения с прошлой сборки: [`51b45ec...7830542`](https://github.com/jameszeroX/XKeen/compare/51b45ec1d8f4a2ca67e0ee51b6384a2e108eeb9d...78305424930af30c59fd0bf8dc2635732a7c9fec).

###### Коммиты

- Проверка размера файлов при загрузке ([`7830542`](https://github.com/jameszeroX/XKeen/commit/78305424930af30c59fd0bf8dc2635732a7c9fec)) — jameszeroX

---

#### XKeen 2.0.1 Beta (время сборки: 2026-06-18 08:20:51 MSK)

Сборка из [`57ebc0c`](https://github.com/jameszeroX/XKeen/commit/57ebc0c0eba74dda49eeaad35f0c813d60a80d67).

Скачать: [xkeen.tar.gz](https://github.com/jameszeroX/XKeen/raw/51b45ec1d8f4a2ca67e0ee51b6384a2e108eeb9d/test/xkeen.tar.gz)

Изменения с прошлой сборки: [`7162a9e...57ebc0c`](https://github.com/jameszeroX/XKeen/compare/7162a9eab73fadeb9ed2efdaaeb2eed8378d3bd5...57ebc0c0eba74dda49eeaad35f0c813d60a80d67).

###### Коммиты

- Commit pull #85 ([`57ebc0c`](https://github.com/jameszeroX/XKeen/commit/57ebc0c0eba74dda49eeaad35f0c813d60a80d67)) — jameszeroX

---

#### XKeen 2.0.1 Beta (время сборки: 2026-06-17 17:20:17 MSK)

Сборка из [`14af311`](https://github.com/jameszeroX/XKeen/commit/14af311e62da940bd5954a495386aed10f583bfa).

Скачать: [xkeen.tar.gz](https://github.com/jameszeroX/XKeen/raw/7162a9eab73fadeb9ed2efdaaeb2eed8378d3bd5/test/xkeen.tar.gz)

Изменения с прошлой сборки: [`ee2e226...14af311`](https://github.com/jameszeroX/XKeen/compare/ee2e22685cdd6167746ffbe95abed577eca067f5...14af311e62da940bd5954a495386aed10f583bfa).

###### Коммиты

- refactor(dscp-mihomo): check in-name rule too for force-proxy ([`14af311`](https://github.com/jameszeroX/XKeen/commit/14af311e62da940bd5954a495386aed10f583bfa)) — zxc-rv

---

#### XKeen 2.0.1 Beta (время сборки: 2026-06-17 14:42:42 MSK)

Сборка из [`7a0f218`](https://github.com/jameszeroX/XKeen/commit/7a0f218e674402dea90c2e5955ccb348709fc7fd).

Скачать: [xkeen.tar.gz](https://github.com/jameszeroX/XKeen/raw/ee2e22685cdd6167746ffbe95abed577eca067f5/test/xkeen.tar.gz)

Изменения с прошлой сборки: [`1a3315b...7a0f218`](https://github.com/jameszeroX/XKeen/compare/1a3315b693ceb01c212244f117e856aa91ef56f4...7a0f218e674402dea90c2e5955ccb348709fc7fd).

###### Коммиты

- Добавить DSCP 61 force proxy для Mihomo ([`7a0f218`](https://github.com/jameszeroX/XKeen/commit/7a0f218e674402dea90c2e5955ccb348709fc7fd)) — MichaelDavis

---

#### XKeen 2.0.1 Beta (время сборки: 2026-06-17 08:32:04 MSK)

Сборка из [`fffb3f9`](https://github.com/jameszeroX/XKeen/commit/fffb3f97fc1b68f6573854ea8f346044961c332d).

Скачать: [xkeen.tar.gz](https://github.com/jameszeroX/XKeen/raw/1a3315b693ceb01c212244f117e856aa91ef56f4/test/xkeen.tar.gz)

Изменения с прошлой сборки: [`ea2aaf7...fffb3f9`](https://github.com/jameszeroX/XKeen/compare/ea2aaf7debf029762c39622fc196f819814f4e36...fffb3f97fc1b68f6573854ea8f346044961c332d).

###### Коммиты

- Improve geofile cron checks and UI spacing ([`fffb3f9`](https://github.com/jameszeroX/XKeen/commit/fffb3f97fc1b68f6573854ea8f346044961c332d)) — jameszeroX

---

#### XKeen 2.0.1 Beta (время сборки: 2026-06-17 08:20:01 MSK)

Сборка из [`5f4b097`](https://github.com/jameszeroX/XKeen/commit/5f4b097398d03dbe756a3a03437c6614eb92cae8).

Скачать: [xkeen.tar.gz](https://github.com/jameszeroX/XKeen/raw/ea2aaf7debf029762c39622fc196f819814f4e36/test/xkeen.tar.gz)

Изменения с прошлой сборки: [`87b0744...5f4b097`](https://github.com/jameszeroX/XKeen/compare/87b0744e4c75f38eacb29d723031766d6114da08...5f4b097398d03dbe756a3a03437c6614eb92cae8).

###### Коммиты

- netfilter: deduplicate TProxy ipset excludes ([`549ffe0`](https://github.com/jameszeroX/XKeen/commit/549ffe0979941006abd26476d60f535d52c2d748)) — MichaelDavis
- netfilter: limit TProxy PREROUTING jumps to tcp udp ([`4846f39`](https://github.com/jameszeroX/XKeen/commit/4846f39cc7af3f68bf6e80b0244efa559ecfa376)) — MichaelDavis
- netfilter: scope TProxy all-policy jumps by protocol ([`e5d2573`](https://github.com/jameszeroX/XKeen/commit/e5d2573bc60f6144f05e118dd2954e22186653ee)) — MichaelDavis
- netfilter: limit TProxy OUTPUT jumps to tcp udp ([`5f4b097`](https://github.com/jameszeroX/XKeen/commit/5f4b097398d03dbe756a3a03437c6614eb92cae8)) — MichaelDavis

---

#### XKeen 2.0.1 Beta (время сборки: 2026-06-16 18:18:57 MSK)

Сборка из [`e79d3d2`](https://github.com/jameszeroX/XKeen/commit/e79d3d227651e7905417fce97074871c0ea4e3f8).

Скачать: [xkeen.tar.gz](https://github.com/jameszeroX/XKeen/raw/87b0744e4c75f38eacb29d723031766d6114da08/test/xkeen.tar.gz)

Изменения с прошлой сборки: [`0eb8066...e79d3d2`](https://github.com/jameszeroX/XKeen/compare/0eb806600605012e7da82f3084bb5ab9503c0ee2...e79d3d227651e7905417fce97074871c0ea4e3f8).

###### Коммиты

- Исправить повторный transparent-захват DSCP 61 force proxy ([`e79d3d2`](https://github.com/jameszeroX/XKeen/commit/e79d3d227651e7905417fce97074871c0ea4e3f8)) — MichaelDavis

---

#### XKeen 2.0.1 Beta (время сборки: 2026-06-16 17:55:02 MSK)

Сборка из [`5cffb21`](https://github.com/jameszeroX/XKeen/commit/5cffb21f3f3c889b4deeee5744767c762278b6e3).

Скачать: [xkeen.tar.gz](https://github.com/jameszeroX/XKeen/raw/0eb806600605012e7da82f3084bb5ab9503c0ee2/test/xkeen.tar.gz)

Изменения с прошлой сборки: [`ab0f041...5cffb21`](https://github.com/jameszeroX/XKeen/compare/ab0f041c9bbf29142b494d543a771ca21f215b6e...5cffb21f3f3c889b4deeee5744767c762278b6e3).

###### Коммиты

- Add DSCP force-proxy inbound and diagnostics update ([`5cffb21`](https://github.com/jameszeroX/XKeen/commit/5cffb21f3f3c889b4deeee5744767c762278b6e3)) — jameszeroX

---

#### XKeen 2.0.1 Beta (время сборки: 2026-06-16 17:47:25 MSK)

Сборка из [`9c943b3`](https://github.com/jameszeroX/XKeen/commit/9c943b31d848e15bc83d616e5021e528423217ac).

Скачать: [xkeen.tar.gz](https://github.com/jameszeroX/XKeen/raw/ab0f041c9bbf29142b494d543a771ca21f215b6e/test/xkeen.tar.gz)

Изменения с прошлой сборки: [`fecd4a7...9c943b3`](https://github.com/jameszeroX/XKeen/compare/fecd4a72de20028c1f656d3e9fe7010becfc216e...9c943b31d848e15bc83d616e5021e528423217ac).

###### Коммиты

- Добавить маршрутизацию DSCP 61 через отдельный inbound Xray ([`462a337`](https://github.com/jameszeroX/XKeen/commit/462a337a6cbc1aaafa9103e4e3937ea66076162e)) — MichaelDavis
- Добавить статус и диагностику для DSCP 61 ([`1155d56`](https://github.com/jameszeroX/XKeen/commit/1155d569e999d2a2a99c24db8706a353209dc87f)) — MichaelDavis
- Уточнить комментарии и пример для DSCP 61 ([`0a7d2ab`](https://github.com/jameszeroX/XKeen/commit/0a7d2ab28ac11c1c8d44cd4b1f095e5b044b6f41)) — MichaelDavis
- Вынести статус DSCP 61 в отдельный флаг ([`983ab0b`](https://github.com/jameszeroX/XKeen/commit/983ab0b2e6bdac2a35ea3d1b7dd87489e9e4c265)) — MichaelDavis

---

#### XKeen 2.0.1 Beta (время сборки: 2026-06-15 20:27:01 MSK)

Сборка из [`154cc7f`](https://github.com/jameszeroX/XKeen/commit/154cc7fecd3e47dd29c92f966248769e4945e70f).

Скачать: [xkeen.tar.gz](https://github.com/jameszeroX/XKeen/raw/fecd4a72de20028c1f656d3e9fe7010becfc216e/test/xkeen.tar.gz)

Изменения с прошлой сборки: [`a0da5d9...154cc7f`](https://github.com/jameszeroX/XKeen/compare/a0da5d9fd58c6110c6a49a17333371daf9322697...154cc7fecd3e47dd29c92f966248769e4945e70f).

###### Коммиты

- Improve cron checks and binary install flow ([`154cc7f`](https://github.com/jameszeroX/XKeen/commit/154cc7fecd3e47dd29c92f966248769e4945e70f)) — jameszeroX

---

#### XKeen 2.0.1 Beta (время сборки: 2026-06-15 08:09:55 MSK)

Сборка из [`6db2d34`](https://github.com/jameszeroX/XKeen/commit/6db2d341ddb5c26bd51bed80fa5b8d4e9082e410).

Скачать: [xkeen.tar.gz](https://github.com/jameszeroX/XKeen/raw/a0da5d9fd58c6110c6a49a17333371daf9322697/test/xkeen.tar.gz)

Изменения с прошлой сборки: [`a69af34...6db2d34`](https://github.com/jameszeroX/XKeen/compare/a69af34253d7f3ed281d30f5ac28d46ab8711cf3...6db2d341ddb5c26bd51bed80fa5b8d4e9082e410).

###### Коммиты

- Fix geofiles/GeoIPSET handling; update docs ([`6db2d34`](https://github.com/jameszeroX/XKeen/commit/6db2d341ddb5c26bd51bed80fa5b8d4e9082e410)) — jameszeroX

---

#### XKeen 2.0.1 Beta (время сборки: 2026-06-14 11:14:33 MSK)

Сборка из [`493f659`](https://github.com/jameszeroX/XKeen/commit/493f659f220ca87f7460df702b20bb38d2595fbd).

Скачать: [xkeen.tar.gz](https://github.com/jameszeroX/XKeen/raw/a69af34253d7f3ed281d30f5ac28d46ab8711cf3/test/xkeen.tar.gz)

Изменения с прошлой сборки: [`fd50924...493f659`](https://github.com/jameszeroX/XKeen/compare/fd50924ad4b9895d3217e830a2b29d9b099acfb4...493f659f220ca87f7460df702b20bb38d2595fbd).

###### Коммиты

- Update file_cpu script path ([`493f659`](https://github.com/jameszeroX/XKeen/commit/493f659f220ca87f7460df702b20bb38d2595fbd)) — jameszeroX

---

#### XKeen 2.0.1 Beta (время сборки: 2026-06-14 11:08:05 MSK)

Сборка из [`db5beb3`](https://github.com/jameszeroX/XKeen/commit/db5beb3451f7ca2a6ad349f8bddb2bd8e6eeffbd).

Скачать: [xkeen.tar.gz](https://github.com/jameszeroX/XKeen/raw/fd50924ad4b9895d3217e830a2b29d9b099acfb4/test/xkeen.tar.gz)

Изменения с прошлой сборки: [`ab06a14...db5beb3`](https://github.com/jameszeroX/XKeen/compare/ab06a14accb080c9a4e92b030842c5e448f4a4ed...db5beb3451f7ca2a6ad349f8bddb2bd8e6eeffbd).

###### Коммиты

- Refactor info modules and update flow ([`db5beb3`](https://github.com/jameszeroX/XKeen/commit/db5beb3451f7ca2a6ad349f8bddb2bd8e6eeffbd)) — jameszeroX

---

#### XKeen 2.0.1 Beta (время сборки: 2026-06-12 12:38:01 MSK)

Сборка из [`531b951`](https://github.com/jameszeroX/XKeen/commit/531b951fa0517389c0d72dc0ce7dfa4a56c5cd13).

Скачать: [xkeen.tar.gz](https://github.com/jameszeroX/XKeen/raw/ab06a14accb080c9a4e92b030842c5e448f4a4ed/test/xkeen.tar.gz)

Изменения с прошлой сборки: [`bd74856...531b951`](https://github.com/jameszeroX/XKeen/compare/bd74856d4081c5163a228cd56b911d89b71b8141...531b951fa0517389c0d72dc0ce7dfa4a56c5cd13).

###### Коммиты

- Refactor XKeen version checks and -uk flow ([`531b951`](https://github.com/jameszeroX/XKeen/commit/531b951fa0517389c0d72dc0ce7dfa4a56c5cd13)) — jameszeroX

---

#### XKeen 2.0.1 Beta (время сборки: 2026-06-12 10:10:36 MSK)

Сборка из [`4d71625`](https://github.com/jameszeroX/XKeen/commit/4d716257364b1ea0fab866209e18d9177045a9d1).

Скачать: [xkeen.tar.gz](https://github.com/jameszeroX/XKeen/raw/bd74856d4081c5163a228cd56b911d89b71b8141/test/xkeen.tar.gz)

Изменения с прошлой сборки: [`78be1e2...4d71625`](https://github.com/jameszeroX/XKeen/compare/78be1e2c8fb31dc1933c2014cf65b8b6ddbda48e...4d716257364b1ea0fab866209e18d9177045a9d1).

###### Коммиты

- Refactor geoipset init; add IPv4 exclusion ([`4d71625`](https://github.com/jameszeroX/XKeen/commit/4d716257364b1ea0fab866209e18d9177045a9d1)) — jameszeroX

---

#### XKeen 2.0.1 Beta (время сборки: 2026-06-09 09:47:40 MSK)

Сборка из [`cfcb1d0`](https://github.com/jameszeroX/XKeen/commit/cfcb1d0ba3e00de1c8feb1e802289ced4bcde62a).

Скачать: [xkeen.tar.gz](https://github.com/jameszeroX/XKeen/raw/78be1e2c8fb31dc1933c2014cf65b8b6ddbda48e/test/xkeen.tar.gz)

Изменения с прошлой сборки: [`0f709e4...cfcb1d0`](https://github.com/jameszeroX/XKeen/compare/0f709e47ee30d5e12ac339cd126ecfd244774fa2...cfcb1d0ba3e00de1c8feb1e802289ced4bcde62a).

###### Коммиты

- Add test_health_pre and replace check_curl_binary ([`cfcb1d0`](https://github.com/jameszeroX/XKeen/commit/cfcb1d0ba3e00de1c8feb1e802289ced4bcde62a)) — jameszeroX

---

#### XKeen 2.0.1 Beta (время сборки: 2026-06-08 21:32:28 MSK)

Сборка из [`bcf1966`](https://github.com/jameszeroX/XKeen/commit/bcf1966de935867a1ed4916a5627a3a717a0b56d).

Скачать: [xkeen.tar.gz](https://github.com/jameszeroX/XKeen/raw/0f709e47ee30d5e12ac339cd126ecfd244774fa2/test/xkeen.tar.gz)

Изменения с прошлой сборки: [`a2ea4dd...bcf1966`](https://github.com/jameszeroX/XKeen/compare/a2ea4dd231ff2d4d1e0561312457ba9e6c147009...bcf1966de935867a1ed4916a5627a3a717a0b56d).

###### Коммиты

- Bump version to 2.0.1 Beta and add curl check ([`bcf1966`](https://github.com/jameszeroX/XKeen/commit/bcf1966de935867a1ed4916a5627a3a717a0b56d)) — jameszeroX

---

