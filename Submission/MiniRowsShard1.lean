-- Adapted for LeanEval by Elliot Glazer and Codex. Local modules live under Submission.
module

public import Submission.MiniRowsSource

set_option autoImplicit true

@[expose] public section

namespace SmallGoldbach.Grid.MiniRows
set_option maxRecDepth 10000
set_option maxHeartbeats 0

private theorem p1_0 : Covered 138412038 155189254 :=
  rows_sound (w := 1048576) table basis
    [(24, gridHex% "c8ff41d1b60c2227fdbc17d5fa213dc3b90ca8bcde6a50557cda661eaf98a8bc3aa2609143cb9275175198bf9fd54f200c5e96e7cc5"),
      (25, gridHex% "183cb7e9b4592d120fce30f23f964f7a566f466898a69e7d91d7ad5c28117d25e11380f289659b9c240b3154eb8df3d626bb2f12e6d2145ef"),
      (24, gridHex% "ba1d705e9032c4fc49cda36951296b4375fd3dca63842606fe562a7dc9ba9bca04bd27d12ad5dc22e8c8fdf5038ecff92ac205f2259c"),
      (24, gridHex% "e2303b387f49b640aa9bbf2da43d2d850b8084e0a0861a7631decf58f13c9df300d7da35c82cf0329dd405fcbbf33f94b24f003801ae"),
      (24, gridHex% "2d4807b2c112efc09e7206d33581113f50091d552084602aec974d9f8d0e49bcb9c7a6e84c46d6fd10ab57a370d0a42fc1559bf955ff"),
      (24, gridHex% "28f92c46c31a09942279fb42e0806804c25ce925dfe7f082b001e1f1d5d30cbafcb6f80b05cb2eea8b3c524573fa8f35f8ffc0dddae1"),
      (24, gridHex% "c697d9e8a2e21f1c0982112721290a757f8413c96493c88e8a0722ed830ea279f71a671e20127fcd4570d724694582bd1d30b55fffc"),
      (24, gridHex% "af95ca445e6dbf69f0e127901940c6ecdeea240508a4b20d55968b71b76515a2b359418a0b763f7b812534e12603c2cb8efaa1a4217e")]
    (by decide) (by decide) (by decide) (by decide) (by decide +kernel)

private theorem p1_8 : Covered 155189254 171966470 :=
  rows_sound (w := 1048576) table basis
    [(24, gridHex% "289e0b0cb20c7f0a63524419d89b9a9f85fff89b2a9ea25f934db5e3cbbc6c753b9aad8dd99007c38472f3cf33285605acd04952d3d0"),
      (24, gridHex% "a0bd10bec2a7187fa9ab0e1d3ceb4081ba5d345501681b2c669c77bfdd3b77d2528973f65c37bab227793d2e4a526b8a68d222bffba1"),
      (24, gridHex% "e1df58c0f3c6fe9c548e8d50431dd9eb3e810a97f00f62dfa6032b05ea65b29287ac7664ddbeb7c3275294838a1512eeb380713dd36d"),
      (24, gridHex% "5380c56fd5dc372b29c2d04b23ece608b77eca501021f5edd3512b533efc9ff1228c60e76cf1dda4240c24eb98c9bfbe73cdcfe75a1e"),
      (24, gridHex% "a73ce11b11f04fef8320978d429782a55e301ad65dab0deb339475dd303a4e9abec3d8287acf92d55bd04c0a40bba3e1f4cb5d8e5db4"),
      (24, gridHex% "349def271763090685ecd6b6ff06fc867e51f7342c1ae5cd3ee05b5bced4a68eda749713a9e26d41c1cfd4509009019966d46efcfcef"),
      (24, gridHex% "800707f9f0de5af1661b0fd82508537781ebd7bda76a27ae32d807d4c684a9d6d2f644da13b7bc8ad3dce2e15f862d97c52ec951ea38"),
      (24, gridHex% "6b8c31a96f367fc0ec38c3d5304ccfbcd1d784129ec52e82c9ecf13f0287949611b348adda96a9f2dbdd002e6abf6b1be5d5926efb64")]
    (by decide) (by decide) (by decide) (by decide) (by decide +kernel)

private theorem p1_16 : Covered 171966470 188743686 :=
  rows_sound (w := 1048576) table basis
    [(24, gridHex% "1eeb95cb0a50091f259ce344988b632bf23c03453cbd5a4ee94d9f21a9a86e2554e9779ed3ba76e8e4b8f1f1a66e16a4894cab6a3e50"),
      (24, gridHex% "e350d579ecc3f2d54a334503efe0751923a93b0c5b9f7cfc48175310f77f655819246a9fbae89f8bbdb816d22b5644d62fc1ead6a9f4"),
      (24, gridHex% "691e575b23064c2ec4356c32ed59427dde34859c2d0b610d98e16eacca0cb957e4132e6ffbe05211ef7fe7bc60ea247426e68eb6302d"),
      (24, gridHex% "731aded49a3f5cf845ddcba433e765785cd54e7d57d9bec4f3c05c5f5acf9c62b7f06e4cbc4767dda4a8216ca98bfe2df0bccac51727"),
      (24, gridHex% "b0adf85353c46a8f0ca1c4457275c3d43c096d7801ff844a662b12dd762a9f74f69f8c8bd14df00abf9f9661c090c262d0e970f167df"),
      (25, gridHex% "13c10b36daa4215be822a2c41da2ac32b900c346f5a5b539aec65e196943bfcf3382ee0ff5cf3f3ba656078980c1283262d1bdc3c470aea66"),
      (24, gridHex% "cb28e7cefe693684ea039e50ef5764ac4a2d2424207a129ba7433d6590e74806c2dbb77247c40fa19eb0126a03ba038d953263a9841a"),
      (24, gridHex% "43d7d7254922f9fdf83720fa705d59a92d0f725d6276a67fc091fb16c98a321df1a67132b1f63301380b78cbb50808fe5cbb90b0c1ad")]
    (by decide) (by decide) (by decide) (by decide) (by decide +kernel)

private theorem p1_24 : Covered 188743686 205520902 :=
  rows_sound (w := 1048576) table basis
    [(24, gridHex% "9e5259b58871a4dae8f150e66b603edcb2e70c95873ce5c901a0629417e371a833465e122ace3e51bf49bd9ba37c6149c979f26f92d"),
      (23, gridHex% "3c2f571829828c9e91af52015ef01adf7ea8ccd7f540b8b9bff1d22167bf8205f0cc17d28193df2ce1c0ee262ee1542ac327bfc"),
      (24, gridHex% "efd55af539bd7c8dcfacbad067de2d5d424d45628fabc86d4e0aa21b67d6fd7436e5bb52061db7ec31b2468bf9d1b9f77be4e0181720"),
      (24, gridHex% "2b44439cea7e67e18264c5904e6ac94c3f2e12ca68fff35deeecd848f464502bcc2d2e1b525d3d0076224ef194d05ecbdfa9801528cc"),
      (24, gridHex% "aaf196926ac53b0daadcd61eedff6ef16adf112caac7d09d80f8457a78ca3773ea1b55252d9c99c5c4ac7e8cdc103130f6c66428ccb7"),
      (24, gridHex% "95e1a1f009fdb1553b0b58238a514be3cec59335af4de70083aabcca37a940c52528db39361d45dd64cc7408d4c836b6bfa34e96f0fa"),
      (24, gridHex% "820aa4dbe1bc94ad8d37e0680ee2e33c7613bc377a8c81d0692989e7bf08e36109d0d8858995ea7d94bf5eedf5409ddb6371c6b7aa60"),
      (24, gridHex% "45e02bd31d8c230690234476bac7fb448df34796c072ffa515e297a9457c57fc68f45072cad4cb54f05277baa4f6063fe57052083a40")]
    (by decide) (by decide) (by decide) (by decide) (by decide +kernel)

private theorem p1_32 : Covered 205520902 222298118 :=
  rows_sound (w := 1048576) table basis
    [(24, gridHex% "72444090ae1d1850887e1ab79292e2c4776d91fd968ff24f9c6c2beca03ebf02551c3d9b7b9073a5cd905d8baaf6d3227e5ead6a5d65"),
      (24, gridHex% "9ce8cfea5ae5cbe978c2863077fb7f70205d2d4b7c96ef80fdeb475972bad9c9a9c2eddecca1882be2d25c95d29d4e61010832fc8a77"),
      (24, gridHex% "977f075215ed613728226ace5feb4e029a607541ef2c277a5595d75d9e4eda1be50a3d21942a8177b994a3a962c3c78fc9b25e339ad0"),
      (24, gridHex% "897e5b316812d28a445781f3d664ac8ae6ed0fa46eed69c88f32a0ac60322203e71d8a7ab5437401ba442b0a44cc580f441f353acaa8"),
      (24, gridHex% "eccaab8f1feba0034ca1b8ab456a6c1e29cf8d106e1052b46ea6a02e9d92149bf4d4b167d8be34253b3a88d0af85e09d1076242d7f6e"),
      (24, gridHex% "feffd9bb712ef11391ee44823c792e2fc347ed7b24e99d059cad15e034151d02cc138c12e478ca6fd049f42abd3432a7f78e8758a1c3"),
      (23, gridHex% "661c0929946c4be6a5884a9a897014d6c349c8bebea67be42758459c6897cfc2bb0631ab534ffb05b59f24ae626ff111789f8a8"),
      (25, gridHex% "756ed61cddc02d3c3cd9be6c8e086180c700730a6ad16e90db6f31cd9263de9e0af0527bddf383404340d3af7c073cb36aba3847ad2c08a7")]
    (by decide) (by decide) (by decide) (by decide) (by decide +kernel)

private theorem p1_40 : Covered 222298118 239075334 :=
  rows_sound (w := 1048576) table basis
    [(24, gridHex% "6e35859a832c89309a7423bd42498ec8b2793ea488c030095ff1e98a0b316e08b5697f2879f5c2903dcf7d522816a79d9b534494949a"),
      (24, gridHex% "13bf1d2153075e9c2fd9b2825b9fdff98dc93a49486d7f91e5142af53211b0eb1f655aad67927b7759fd68bc02bafde43600a04a6298"),
      (24, gridHex% "a087766d615dc78a5ec67f6a51a9e0e4c4876e5ba4e5fcaba74fed360678189637432b1bfe2ab30f8c24a665ed76e5c78fdbd3f97d76"),
      (25, gridHex% "336657bc84819772550271dc910cb31ba4d1b0b5e067466b6efd9146f4c16fac3b173d2b24d8fa49b4461e6843c4a93da39cb470665ed35"),
      (24, gridHex% "750ff08b354866ac079df23512b20bd788451a1e539ae3264ce7af630905bfc960191e81fb5c14b4d1d4eaf8743c03c2da670b0755b3"),
      (24, gridHex% "59df40d19c2a041ac36dbf472e954e6a989d6ba688c298bea5671d9b33f0f5bf1f94a8d647f08ad2402b3d897dc4e2e25beaa23f4550"),
      (24, gridHex% "d83b13617ad5fa7623bbd6593970ae0d38fb5cf2b25f72e5e03b0a2ea71603ddde89f0775e98c1016667c7ba4bd6bf9e5be52b55a1c5"),
      (24, gridHex% "c57e79106bb869109acc3a92c9dcd433ebc250c1ad0010c99b691936ad6c89487c1acbe636f4c9dbc8ca6a6d259f3a09945f4787ace")]
    (by decide) (by decide) (by decide) (by decide) (by decide +kernel)

private theorem p1_48 : Covered 239075334 255852550 :=
  rows_sound (w := 1048576) table basis
    [(24, gridHex% "f00ecb32605954251bc2e4d10bc4662951fc0ddc3f81d4e1aff1ed9209b8126782fd0ec77ee7b93ac081377f102a7017858f5b57c43a"),
      (24, gridHex% "434eb022a94d199fc806fa931ed8cb99e83f3096e3c5a6d64251cd9a591aa4a14f0c5ea7ebfde54e8b901aa9063f5185226097e8de72"),
      (24, gridHex% "3b1eb29797e1f7d2b5505f48d025dd0f05e59cc5747cd210107b88100f97129d05e630258d650f00be8b5c6ccb1d322d40295b0fa81"),
      (24, gridHex% "d478bbe61afc1d30185fd09a79a9cd0eaa640836319ed900aec70b42103293c1fd2cefd874abb1289716c1dc650b80d8044c7f6f5075"),
      (24, gridHex% "bf7ee1792b673afffd1d0f247c8059fd69173ae9b0fc09654c81d150e53cc62a875f4cfaa073f676898807dd912c67359e482cf6595f"),
      (25, gridHex% "1de720e155d41c0ff00b38cbc33498592a1776319678ce16cd95be2f893a33a982676fd9d87473faef027af18fcecc2a741ed9e44a7a196a4"),
      (24, gridHex% "ccd313281712858824e06709c896d56f8a641b0d6ac69af30526db1ea6fe619d79117343571e47434ed6c7718198e8e1d46462764fd"),
      (24, gridHex% "8f09244a1f1aa0655afe3666957a29c0829ddc04154449100bcb21ceb4c74cd7265f89a9bb16f789029aab4538ea6875054c86a107f3")]
    (by decide) (by decide) (by decide) (by decide) (by decide +kernel)

private theorem p1_56 : Covered 255852550 272629766 :=
  rows_sound (w := 1048576) table basis
    [(24, gridHex% "218999311a3cc38a9c08f58e0fbd4c6918058962e0e83006ddb5499d42962df96c01444c52e891be0f26f8f1b378725af52514ee2d8f"),
      (24, gridHex% "3d8be7a81b11fe0d1ace30bb636a91a7c986aab00d88ca20f98bda509b17e1f16752e96d54cf9343ec2369dd0bd6439e04a46d4978c0"),
      (25, gridHex% "21dddb7e6fa2a50464d020cf3381723ed5115394fa102a65bb200480d599f7de21af459140a56f4fe13b325b1041514f7b48d23b94246b062"),
      (24, gridHex% "feeb66ffac2a6473bf3846e0f747256abc7dfca2084d3b1fa85782b433e397a3da8be7c4dd3a1da0456e50e80f892459a8c513563c1d"),
      (24, gridHex% "5eacf424f02d2ca63c83f7855903babf7999165b97bdfd8c11669151d3780bf1c8448c080421ed6da91f35deeaefaad51e564943a3fc"),
      (24, gridHex% "727eeb50b12867b29a2ff66c819f2b14b4084325d6b72b59ad1eb3b28627ecfdd55271ca625235b9125425b258185cf6b85546275453"),
      (24, gridHex% "334546a53fb336706dcc2bac8e413aa190f658fe13e2e8b36dbd653372035aa9595a47c68b69d4da8721fd002cf8d97e2b9a8e0b0717"),
      (24, gridHex% "108ace6cfa4f6968efe176d1522f3cd115af94ca067ab146ab60fdf76d2bae940ee928ba785085da745669a8b4af1bec96019780f011")]
    (by decide) (by decide) (by decide) (by decide) (by decide +kernel)

private theorem p1_64 : Covered 272629766 274726918 :=
  rows_sound (w := 1048576) table basis
    [(24, gridHex% "71b8d20b78a15f64936a168ee33dd41df5408d551d2f1709cabfcb8daa9b86e6c3f27d2031fa9a9bc9f1a3507763476b4e1ff40c20d")]
    (by decide) (by decide) (by decide) (by decide) (by decide +kernel)

theorem shard1 : Covered 138412038 274726918 :=
  (Covered.join (Covered.join (Covered.join p1_0 p1_8) (Covered.join p1_16 p1_24)) (Covered.join (Covered.join p1_32 p1_40) (Covered.join p1_48 (Covered.join p1_56 p1_64))))


end SmallGoldbach.Grid.MiniRows
