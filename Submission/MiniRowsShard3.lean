-- Adapted for LeanEval by Elliot Glazer and Codex. Local modules live under Submission.
module

public import Submission.MiniRowsSource

set_option autoImplicit true

@[expose] public section

namespace SmallGoldbach.Grid.MiniRows
set_option maxRecDepth 10000
set_option maxHeartbeats 0

private theorem p3_0 : Covered 411041798 427819014 :=
  rows_sound (w := 1048576) table basis
    [(24, gridHex% "27a529cd5afee524bbe4e8733ff743f6ca7186149ff0d6897a84438306690ffe05d3a518292d3e3a3085c602f87ad9d7fbd27bf78cb4"),
      (24, gridHex% "bc1c63f2b0d4ec01741bf5bdf9e2815108c92624a69a32d9c05cc8faa3998699eccbd93eebfca686690a1b02044739b7476fa3e0b8ba"),
      (24, gridHex% "a7df5d417d45b5428e05b933401e43d1014ecf9ddabfdc9c7ffe18ba6e2cb78e3439682ef2a64feabeb31245cb48d343ab1eb6a3d825"),
      (25, gridHex% "33f7d28652bbdac9f8104882b9bec98dc94829ecd6ba849e361b64a0b5b67f4f1e6095749f61c1048a346b4123a37629c88afc3cc0b8a4218"),
      (24, gridHex% "e852427d9a4b78ebf8419a10c277d3e1ee97df625f93efddc788fca01f68e7c46a451e05b99baba1134f5d4530b0ec8f34f1e805836d"),
      (24, gridHex% "cd9dedc013ac554ac2d9b64bc1e2791e672052a530134325a8935ce98ae011c634e49644d20f7b546e92a81e9ec74a7b22eec3d60b94"),
      (24, gridHex% "1bdf856458a199636d01548cb9344ecb65b7ad3dc875071d20ca6599a4131afafb0f4dbdbc93193bfd6d9cae09e0666295bced80e8aa"),
      (24, gridHex% "7f6aab9c2ca84f650a2a073286e1984008c13c92b22206da1c960ab43842dd6b3460827b66a6e97e15748d02c19539497c61699e15a3")]
    (by decide) (by decide) (by decide) (by decide) (by decide +kernel)

private theorem p3_8 : Covered 427819014 444596230 :=
  rows_sound (w := 1048576) table basis
    [(26, gridHex% "a51dd65acc1d1866dc81d04ca9382d8639ad53b42ea419784e8871302aa8a956166087c27ef72eaea4e8fffef2d404be869a74155c1c3900b6f49"),
      (24, gridHex% "aa76213a189bb2064eb5a7cb8979d3e89c2a565acf3e43584da5869192f9f532e59f040416dfcc9cc9c2a1acd5cd854a061338d96077"),
      (25, gridHex% "190db7b91898ef8b5e7e47f25470ec53196bd5ea17905e2f5adcf926019e114ac3b8a7de8047d3cd17758b7dc143c6030d84a62fb573b4abb"),
      (25, gridHex% "3fae7df4449dca97bf70a8e9e8260ab90f9f483660d4f9762d18310dc0df7a30341b7edb8437e6f2ca0a355fe1ca46eca7484351558ea496b"),
      (23, gridHex% "2a443cd38bd6be3eb35591a48bd09e211208348e7aee2b24710e2165c014a8c696ff63d53056cfb26a61eeeca30b4633d520dbc"),
      (24, gridHex% "2c1561f13b22d87477beeccdf275a630d2f1de063b8cfa1c4c5c9bc4108290d81aef30cd459356e6f61d43b3a738203bdcfd036f45c6"),
      (24, gridHex% "4027d1c72a893470dc2ce55fbfe7e07ca364231aee361a37862b913e7a2bd18cbd98ed6a5a694e858caba1317b5ddd9f8112e9588962"),
      (24, gridHex% "3befb7e4466fed71a2df08dbb6952d91a280e29c7112591d6077d6994688591e516d5dc5f4b6ddae007e6dbbd81ede14f60639e4e7dd")]
    (by decide) (by decide) (by decide) (by decide) (by decide +kernel)

private theorem p3_16 : Covered 444596230 461373446 :=
  rows_sound (w := 1048576) table basis
    [(24, gridHex% "c4ec534d308a716ebd526e70042f1b9d0e1c7d3530393cac84dc0549224fdff95f7d10714f65c543ab2db8dab04011155956f8f4afd5"),
      (24, gridHex% "9a67e4ece16d76dd67da4a4020b917f95923a5b2766dc76f1dabbda24b54915a89dda2ee80b9f8d1d4e2eea1fd75c20902543b984d92"),
      (24, gridHex% "aa4570d0a3451a573ce967c8c6f7c3f913ff0ad8a4efcd3006839248fdb45e33f04b78bc3f81c6c86f4d1a2b781c849ab6db9bf5a373"),
      (24, gridHex% "fab85e877248b94c6510734cbe0180e4a41168401ccab2ea05c0c3f8cf910e5be0f1ba1aa333022dd55a44ee0575ea4d5b7e542bbe3c"),
      (24, gridHex% "10492cdaf5d1379c3194f65fa47de18b4f905429f6c0d951582432469ab9944011991be5552052968d7c9d4a1c535d16a4a6a715a7c8"),
      (24, gridHex% "a3f9bbad1bf9133fda6117de44f38a3e460507f8e34177781db9033bf11b038e1fa95b1b3cde07c491dd091967bc2534f077b4dcbbaa"),
      (24, gridHex% "293b35bb0bc13ce17648fd2b68c8acba14b08b8ac72f97e0662ae29ae62aa3300b66506c17b47ab64e23b4606313867dce9726257908"),
      (24, gridHex% "c7bde46a41af2eb2b6af3e9e63a05e56067eef922e9f11cd9b6b1824b32c15e5a7fcf13dec9ef1b6e2554fee7320d6658d1203a62f67")]
    (by decide) (by decide) (by decide) (by decide) (by decide +kernel)

private theorem p3_24 : Covered 461373446 478150662 :=
  rows_sound (w := 1048576) table basis
    [(24, gridHex% "14726f024d04eb0f9ef762de2b4c66da289e4bb8870beb1f8008fdd9c7659f73f927ae0e16f14f7a04fd96b0b268a387b544ebab4fe0"),
      (24, gridHex% "8f683835599d3b287e79b90d96f8d408028c85204ef8575d76c5f95b781326972b83c7fb524e9712512e69dc1692fedf431566380eac"),
      (24, gridHex% "aa926df07295b7839f18838b4b9f47e1135487c833a33c4f645a1c5dd029f51ae1025f88b8d30fe9e8a2fdce07b8fac436f0f9a6f93b"),
      (24, gridHex% "ce777217587be40e5bb41dd63a47c6ea4b9a1e9c13b1417e8f7c31ace77acc808afb23ee689604c89172c5c557849e2a47112f249d5b"),
      (24, gridHex% "836b92bb7f2545ee1237e4a03936265d4bb06db71344fa470fac019fa6c9927aa9f7d2f9fe1c0d4e280835557092d2449f3eea4afc0"),
      (25, gridHex% "3deee1462c84a1c77336b0b70f4c40305ef5b4d7dd865d81b7ef0db5374712906e66988f26c7b7ba722c331fef66cf37a8586e8c1f9b8366d"),
      (25, gridHex% "b9babaa399e3b1a7761eac8afb40ba8705fd19cf3d8a5bdd1b18c03dc896b89833bcc9b49884602f5ec8c1ed132685da3d07b4740b6d08a4"),
      (24, gridHex% "99a514e8d827ed51651750828992793472c9567977ddc88f91555e261f5392c1234ca8d849c98456abf463f784c25ab0e76f1bba38c2")]
    (by decide) (by decide) (by decide) (by decide) (by decide +kernel)

private theorem p3_32 : Covered 478150662 494927878 :=
  rows_sound (w := 1048576) table basis
    [(25, gridHex% "c29131bac6a45c884baac6ee059ae1dfb00fbf2f6a777b1131e27e756e69eb5439f9eccfd938b5b2d76a6cd155b68e1990b59b225d3627"),
      (24, gridHex% "7559edf964fac1eba62e74a2a37ff15a3466a2da2f280416a97736ef2691fc0f376ae8bc4caba57cff1b6b8e114b83f3567b814267e6"),
      (25, gridHex% "2c7514de0c3e2b334803d848eb632ad9dd5e1ca2021657a70844ac0ffe2f691f6eafcbc07531d56e99dd28ddbfee5459f4ef90a6a79e28e99"),
      (24, gridHex% "1d5d3594a65b48285b17e4c90d66a9c4aafe8ebb02848d42720a3d3fdae98c3605da4631c5f84f9fda6e2041d1531d7c8f55abfc559c"),
      (25, gridHex% "fd3b5513c37a45aadda9644820662433cd7d769a3f2f210b4900d5c0869cae2a6fecf502c47eeeee5fb6e2526ec6816819c45dd045572df5"),
      (24, gridHex% "7f4057f8f9610864ae352b0468a36f6d18a5f2af1366f74e00715b0f73c22a700936236278d9f40f2086940118785b01815474ceb2a3"),
      (24, gridHex% "77c1a3f65eb71bb017d4624db55d746887af65d76e1a7a0edd98e0cf4cff5d54b65049ae22269d0d7d8ecc69bb04c7367f92f7a3184d"),
      (25, gridHex% "1306acf00c13f1e1660819ef301bee91cc258248981144fecf6a35938d8d8c0d3634cc4b1af63f6fb10b4b907585a1e3234fd06a2c6ac7eef")]
    (by decide) (by decide) (by decide) (by decide) (by decide +kernel)

private theorem p3_40 : Covered 494927878 511705094 :=
  rows_sound (w := 1048576) table basis
    [(24, gridHex% "b4d3999818d5dec341fff0eb1eff3b7031e11cdc6b1893a4a4572d384aed8dfe63520c46b941ad24a2a1e7c4d141bdabefc98bb653a1"),
      (24, gridHex% "858a558a437bb0a89a0e85b27d321b555dabe4db6f024ca9eb5f895205ba3481b55594bcc6db661e089f9e77455f78bdbe97891f00fb"),
      (24, gridHex% "8ad66a657ed87a9c1f3729b16b0477562ea15fab40374f8311ea972e965e7f2fd7c3190856e8a961057c3bb8a4d94d8f4d789f4b237f"),
      (24, gridHex% "8259d9906f603332dddaa881a04318d905c419ef385aeb1ccdde606da51ff71f95a60a12349b5670dbcd5637a96a810810097f4960fe"),
      (24, gridHex% "6daa72664ce678ad1e9f61359ddc19a6cde08437142dcd2ec507d537973aeb09b3e6f9bd6f7d6b1cdd36d64958bb695ad8d2deb1ecd"),
      (24, gridHex% "2980769ffacb764ee55e6d2e0d74dd236e8b848259f38c521e3b7ac761ca656e077adc59b549e80bc768c2dfbfe28477086b85f325ac"),
      (24, gridHex% "426dbd27920ca693fa203b092f18b2cd2f0722620b44393a6b3fc71ddbb2499411888becc5b2d01f56543fe21edffcd66ef6f92adfae"),
      (24, gridHex% "2bad55bde271f02e76f66bfd0b48324fe7dcbcb2991bc70a6d8d6fcf9ef58e190a9e093f1fdd8a49513f292a249465b0bdd0576a27f5")]
    (by decide) (by decide) (by decide) (by decide) (by decide +kernel)

private theorem p3_48 : Covered 511705094 528482310 :=
  rows_sound (w := 1048576) table basis
    [(24, gridHex% "72415ed1668229202aeebb1008c4c07346594944aff34d92b112e9742657247aaba10644727f66a273cf76ad742dd81f4e70af505291"),
      (24, gridHex% "77ad21bee61cc9583e8fadc3bd6fbb7ac4c01df527b9d955d8a36e9cd8fab85d299dd7e8bf2c911e84f4a5ce277a192013aa0320d5a9"),
      (24, gridHex% "e6bac35ad070f56393136630800ab3a3d2aae2319bd67916e527b8a3989a2245547b9ee3d56bd5efbb5c2934ce2026486b3e4d644120"),
      (24, gridHex% "3a9a406a78870454b389d4487cc5d9302dfe685e1cca370a185118d2adce5b3845260796faa874e9f2c7997b32afba5b4ce0fad75dda"),
      (25, gridHex% "2a733fd45ad96471e2f06d987ed3d88b4cdef885c746deab8ff12e5512af65f5390fe80d7d94b203686e3ad497dfa354be4730f0602994aea"),
      (24, gridHex% "26b42c61ac1778d315d4f47d6ac3c3de6945302521c56c27211ae80c92e9feca62f8dabcb0489f2fe718e65283c57208babb343b7eb2"),
      (24, gridHex% "460a1bbdf63b574f6296d6a9b55a2589e44c008c6bea11c05f115770e45ec6062335ac66197df368c1acda5233fc794166896f8d5579"),
      (23, gridHex% "b0d3cc779089015b5c4836aa047265b19c193a436301f6f034fcc81ea6e59e1137ad1d2a2a52d1112a762cffc5865439a53d555")]
    (by decide) (by decide) (by decide) (by decide) (by decide +kernel)

private theorem p3_56 : Covered 528482310 545259526 :=
  rows_sound (w := 1048576) table basis
    [(25, gridHex% "5ead5cdc1f8b8a770dc121ebb6c2e4658047cd5b11bb8b99adfb6cb458fadce20d2a065399d3e6ce02219211e802205a08e7d9370a1b5f2"),
      (24, gridHex% "dd41857cba8b5bc635129d6baa623258ad43351fa4945048838ea1d2f00c6ada94f42804a83b2d0a540b68ea0f8d735005ce616c8b19"),
      (24, gridHex% "3bc50e2b99e60563c3d1884b81467ca8e2fb13c6d3ec948f8964b8cec11afe0bc3e9589b62f51c7190ba31d956d148a45a60436e0868"),
      (24, gridHex% "e42090f64e76d2f22b69bb1327a5c2008c7e6e2a84ae4726baba2d57b84b95349c41bcc1a66a1a36bad7c9312ff2cb6abc886c87443b"),
      (24, gridHex% "8fa9e7c71a7dc0db2ccabb4a05204729333494038079766e3cae3fe16beacdb1988cb6bbf8c1e489f653b613a8800f2aa74ceb988f06"),
      (24, gridHex% "fb50eee138d78f5c9ab5ae3c5672a58d179c7cd76ddb9cc7f3f4adc123364d21d73e049abf5ef5434510babe4b64e0ee01b2cbc897d8"),
      (24, gridHex% "c4d8fa63d9b21a39c01ad10d20526be5bea8dd46632e224a65694b5981e082180422db6283f610fa54b44cb8c31ca60409fd6204003b"),
      (24, gridHex% "e3ad976e48a207f8f98961dcd4e9ca5cd62b0f1be4da6708bc7cc84111af17472cbceea484534a0fa614346a852f0d242b763c03cfc5")]
    (by decide) (by decide) (by decide) (by decide) (by decide +kernel)

private theorem p3_64 : Covered 545259526 547356678 :=
  rows_sound (w := 1048576) table basis
    [(25, gridHex% "3fd2c29f5fb17b1f117f65172b2e49edbb865bfbd6570415601e16ce04c1ba8f7a8c9afcef1212d0dc17fa1ffd4da179d3c229e36f4326247")]
    (by decide) (by decide) (by decide) (by decide) (by decide +kernel)

theorem shard3 : Covered 411041798 547356678 :=
  (Covered.join (Covered.join (Covered.join p3_0 p3_8) (Covered.join p3_16 p3_24)) (Covered.join (Covered.join p3_32 p3_40) (Covered.join p3_48 (Covered.join p3_56 p3_64))))


end SmallGoldbach.Grid.MiniRows
