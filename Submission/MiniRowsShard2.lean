-- Adapted for LeanEval by Elliot Glazer and Codex. Local modules live under Submission.
module

public import Submission.MiniRowsSource

set_option autoImplicit true

@[expose] public section

namespace SmallGoldbach.Grid.MiniRows
set_option maxRecDepth 10000
set_option maxHeartbeats 0

private theorem p2_0 : Covered 274726918 291504134 :=
  rows_sound (w := 1048576) table basis
    [(25, gridHex% "21af83a3d9741edee98044da5c7c72c35c4d267c6dbf42a79b74c7dd13d62b0f0d8c7d2ee653cbf6b2e9f8b42e9b5201382699479da7f90e2"),
      (25, gridHex% "3a75ca1e4e2b044d24e1fd97a259ef0d608ccef5039cedc02d3f671d34b8ba6caa984c0df8ca765669d5a39b049ce3a7a6aa040179ff45d73"),
      (24, gridHex% "72e70ab2fc86d37eec81af9a4e0dd36ea7bf7c1c734971c248af64c98303bf746d73e2ebc3b89eaf13dacd6629e88efb9d0fb6b70bf1"),
      (24, gridHex% "51ef9945b55f2d522ff2f07dc90c7f85fbbd58f3f9b889cd9f37e91dd7d5225626c841070100fc867124e69841d510deb9a9a52849fe"),
      (24, gridHex% "fccdd86bfb8cc6a742d63d07e46d616d83cdf59b4aa239cbefb81f26b03a103fdac38c14e024c1abf2e9198407f1a6d9726101d85a2b"),
      (24, gridHex% "54bf71982c549912b9e1a9be94e16a73b19e6bb1694dde2c09e4b8e61ab2b58a916c0d32cd0b87449f3edf04dcebcdf132c435e1092f"),
      (24, gridHex% "a419d454e74db86e075e5309ca9ed0a94cceae6dace63726b6e039402661ea02b02f60a6c34a8b13cd042d61ac2585b33eabc0d00ad2"),
      (24, gridHex% "5ed0b717ba275afa43b8192a2ec78f52813e320607b706461061094645d146eb2c84ea384a73a6797b92a8327245ee06f4afee6eaa6d")]
    (by decide) (by decide) (by decide) (by decide) (by decide +kernel)

private theorem p2_8 : Covered 291504134 308281350 :=
  rows_sound (w := 1048576) table basis
    [(24, gridHex% "27c16437e82ac5f5359be68cde2aaceaa3f257c0d3d99fc95ff05d1b3f18f50c9de0a0f194dc34bd89062c22a170bbc4494a080278e4"),
      (25, gridHex% "2d6bad7f8f3fa583dcdd16aca5a15570444c571ba37ce5eb343265c5295dbd473d0c0de65fb5abaea73aefedca87d98f953b49d797b25b592"),
      (24, gridHex% "8e84587f610d877a4709533dfa21a0ffc23e01c8b11e360a8b02ef038be9f4e0b308e9bd29c8f0ef664c7e4ab41259dda55d6785156f"),
      (25, gridHex% "392cc561037980c4eb344854ffb845450c800575d3e205296f4bc2d41453665119013d80c2d9e4a66383b53acfb9371fbbc8f54b60b9e5c32"),
      (24, gridHex% "8063625d9e0942565155cfc17d06403e411752f79800c313924162337dbdcceb8150a6b6ab9128a28b482f4b30bd6071bd59e9459680"),
      (24, gridHex% "5ca9ba588fcd6c4a6c8cd5d20ca3dd504b3b6d1fbfbf66832d89e9eabe401f9a0fc5cdf541a152d5d10ad482b55501d6300cc9fbf9d6"),
      (24, gridHex% "74a268e74467031aa6ca3d6da1cf4c45b86f7fce2058591f0618704b05cb6946b19cddc907959effcf52dc2535859ca6615d283dfeba"),
      (24, gridHex% "5fe151f83b7d81871b106534027951e54b5d90357ac75702e61c5b53375c11c16b5829dc60703141f48e4df6aea6c5246c40c56b7911")]
    (by decide) (by decide) (by decide) (by decide) (by decide +kernel)

private theorem p2_16 : Covered 308281350 325058566 :=
  rows_sound (w := 1048576) table basis
    [(24, gridHex% "1a8abf84247249b6382c97a29cf2ff03e917089b1eb8187a37663159c69285d6df431c39390c48e854c30c36a4770ed33eb68a1ea872"),
      (25, gridHex% "7925f5dc12e489d854ffbfa71cf04a6173a019c7870c0f1a0a6194d6a05f1edc48bf5ec40faef2c020ee0edf6bc468d53f2c76832acead85"),
      (24, gridHex% "71db6ebe83cd8c2a19d26795cf7c0bb34e871e19b4156619a8c93685c6fb0bb4b89ac00ac3f10f24666120435451d922ce9832fe7ba6"),
      (25, gridHex% "ec63d28da9554feab84bec6cbfbfab884433b108fcc076cfea7489aec4b0176a31f9c43c9059712cdca541341bc2e9e8a487bdc303e0ee90"),
      (24, gridHex% "ddcbad71fd004ee79a904a2aea308c48008a470dd6f048a7954616776db1ad03c02211e3aa51367e3e076ccdd9cc0472829375e21513"),
      (24, gridHex% "949937a6d7bf34bfa6b3d896c473dccde8af292fdf425153aaede691bc475a89632b06e10e8e444b850dd2cc61b6f157ceb40d04c57d"),
      (25, gridHex% "3616d68c5108384e70c3b0cf2195582416fde9fb9b4154711532b9d4489fa86be5ae27743ecf59cbf87a63dce20e0fe3f27ac61d17db13354"),
      (24, gridHex% "6e4e3f7b62bf8ce7ceea8add2fafdbd9ba672f86b38c6f111e97a191ec9d889e11f783fd57c99071620ca07c583e8b3aa1b2bc43c5ac")]
    (by decide) (by decide) (by decide) (by decide) (by decide +kernel)

private theorem p2_24 : Covered 325058566 341835782 :=
  rows_sound (w := 1048576) table basis
    [(25, gridHex% "187cb2609b7487fff39cd57a6c860b4f66ea212858ba82044436eda3e9f23d533323b26c5f73acd44e54de9abbd95f302ae5fa832cc44318"),
      (24, gridHex% "e954dd7169b466ddd6fa1010e94ff9809ab7dea90e381a7dbc068e0158cc928b68afa18096cdd20478e1da8e85f831532023797acde6"),
      (24, gridHex% "acc22ab7e6c69263f37429bbe6dae15d1e137e7bc8447a8848b9647f47909e9f2d51ae029ac116f531166668854bed262d942d998ddf"),
      (24, gridHex% "bfe26f289b3cb0693cdb13ddca31a8c1c18b169e6f2239ce179cccc8e158c0740f86e7e8c75c3dd7a0317640bb1a3283637f251652c4"),
      (24, gridHex% "d41d7a62d2ac672699946f7cecef3e6950ef03d84aec8a6389eb05c50bcc752cc611cbcbceecdb04dbdb153ea4f577cf69b879773db7"),
      (25, gridHex% "196dd8bff7a6d1753fbeb8951b3d447205a6b5748a73c3ef19026fff7dd76df4e567040f8a47528e7a2a9c7110bed66b0043413f74486938a"),
      (24, gridHex% "7f024526e6024dd0118f8b0230eb7d504a0e71c597a883d2936dbd4ed0beeaba83b4cc6d39ab3eef3709db919edbb080063a30e35a58"),
      (25, gridHex% "2475261be8b3f9b23dc4a083f03440b50cf677bec0559fc44f489a79ad20c915ed48f50e4268c1e8524824cd2b8ed0b64f1ea238edc22446c")]
    (by decide) (by decide) (by decide) (by decide) (by decide +kernel)

private theorem p2_32 : Covered 341835782 358612998 :=
  rows_sound (w := 1048576) table basis
    [(24, gridHex% "2c2a308ca9c77fa7cdd9c5c1055e2077b85847cfeb2f6ea9e3047aecace3360c1c7fce318de7fea8ff17048cccd3466136bc14b8606e"),
      (24, gridHex% "cd8e7526963a49328d4d99a8e1ba8791bfde2419c3ea3d66b14b2d02afc0f284b919edf61e2b15648c966fbe5daf7883115ce5bca4e6"),
      (25, gridHex% "24f6a297efe968a3f607e116ca3e030079c29b98b5929d24b80abe867708eabdd897e7b24d50da51c2e93d48b20bae3d333043cd11c9d1176"),
      (24, gridHex% "d6e3d0d3c2f605a9b19c777cafd072fc8729c481b06e0d71f00f56ca52c3c6fe466a3f76ddf73aa069740f1f5c007ebbe74bc838cec9"),
      (25, gridHex% "2d3a9873a9d90bed7a5cfde64578ed1032aa8eabea8660bd3181126193c6855da3a1484771ed6a87c252123b346c2625fe463b1588fa59b2b"),
      (25, gridHex% "23e578a42b5ce62a92fc06ddcddbac967b13539966609aa1d89fca7c67fade7e6977677172747ac097889672323742cdb819e100f2803adb1"),
      (24, gridHex% "d2b78670bc8e41cae543904b16c4446b62462104ad2dbcf4993b771fe518d2c1c3c92a6d500f3b1e7109814e648073d709f6fc76343c"),
      (24, gridHex% "de5ef4143d2e04f0a3e5ca6356f9f0e5ba2d114ab9a5d276e8a48575a46bd3811aaee6ecd0128429d1d7c2e0185d4455028493fc0cba")]
    (by decide) (by decide) (by decide) (by decide) (by decide +kernel)

private theorem p2_40 : Covered 358612998 375390214 :=
  rows_sound (w := 1048576) table basis
    [(25, gridHex% "775d5d49c2def693678231ccc1c1fdf139e4d454beccfd859ef0b4f34feb937f64f581cee43847ae8c01120977bb797f0c0df0a93e86c6b3"),
      (25, gridHex% "212a9f77dd07c3593e5adffab632fbd14cc4c8a8f66e5d89d45e3d296fdee5649ea18b0c617d808ee508e4ed07cfc07d993cd7a214a0c8d6"),
      (25, gridHex% "2fdb542d383c1ccb8b0a3e7fd2f3d072cac01e81cc32beddf8671ac6f34156a92a60dc497e671dc9ab9525ad7413b005f28dcc54ca3e36b41"),
      (24, gridHex% "8e1b26f7ba6ded7ae32e03f743c49600ac2833bfab20bf43ccf63827497fa303ffa391bbdbc98125bd3850c77e8a4bb2ec60d59b743e"),
      (25, gridHex% "af16c431186ba0eff49ea5ffb72859832ab6c9930c9267575deb0271502976a8ea24b39bdffb77f8892e11c427adbbf1bbc9d7d20b4141c3"),
      (24, gridHex% "8cac4b5b009190f234848bf0b135b7bf87120478b40667a13d91aafc7189b2273f85127af2e0246e749c54942c0334e1a442acf68d97"),
      (24, gridHex% "33e3d0f8a084b130ab21822c7c554f70e31b837ad50c53f85f317fbc861ba0a2f609111144a0a9a6a9477a32d8d424b9bae79146877e"),
      (25, gridHex% "367eb3f2a37814b7edfe0cc2ab4db305e037f279247e9aa24b01763d905328ee6285566bb345550060d73a8bb157c887d5f6f142df838198c")]
    (by decide) (by decide) (by decide) (by decide) (by decide +kernel)

private theorem p2_48 : Covered 375390214 392167430 :=
  rows_sound (w := 1048576) table basis
    [(25, gridHex% "43e09e8fef463597acbc5b3c5e1790a84906c93a0b46474a340c313c1a7afd3e28a477251f0210b7193b3b7354c778112cae9b4572701597"),
      (24, gridHex% "50c3393a07b9bf94fc63f515a876787532c43c4f7357704c5954d5a8464e134916b9ce1302e1b486bb70c6d44f7d8782558925630314"),
      (25, gridHex% "1be7bd6133d0a122065ba56995ccfdad2fb441fb55b2dbd661cc75cebc14d1b344ac98b83a7de50362457644a69e88bcda7e490eae467b8a1"),
      (23, gridHex% "2d054e763147a65025506d70b7a308491bfe421824682a3874bc92c1a9d318968002a4d288ca008134b790a7ecc149a835ef7a02"),
      (24, gridHex% "4def52b7dab256bfb75d9a51eb131da94b0925a0df012f9f44b4465c23df2a7e6e6d4405bb4a96b3d1b7263a26adbb4ce99e85bed814"),
      (24, gridHex% "bccf5e7b88f0a2546346a551bd416d125979c5d3f1dae0e7b60c7bf6e792f99d2bf13620903fbdf629348302b17cab9bff203da5b761"),
      (24, gridHex% "943a927659ec7068b38df8512c648e5a512f8eed86316af75a2d8cc970f2c91907613abbacfab4704efd35ac3169d198bbe90b4596aa"),
      (24, gridHex% "5d5199fc66fbccc877092fc4f6cce12178489b65c4ae198cc804c73ea3b0664b4bb19f10c4dab4fde4ee258c19857240223d51a0ccf4")]
    (by decide) (by decide) (by decide) (by decide) (by decide +kernel)

private theorem p2_56 : Covered 392167430 408944646 :=
  rows_sound (w := 1048576) table basis
    [(24, gridHex% "7b4818614bcc2ae59e7a153357fdb8f130f8632b4cb31063da85da7f950e1f265268bced4500af142da294dcaae57348b790b8fa58b3"),
      (24, gridHex% "833c8e1e12d61075fc7eee0a7fd02cb0fb617de16484a14334d6e16592d8d2fea4c2b38949919bd5f3c750e43a99d17cae49d14e0260"),
      (24, gridHex% "349f66c0562fc2887c0f03b27f73ea3bf45d8de92ec759575e402bde92e3a8e5798ccc8e9af0f1ea4ed2f2112413afffe869e75315b2"),
      (24, gridHex% "ca1097507bca6d5551bb4b5cd0a532fd0569d3585c9a992014823f54571fc7ea36dc6073866f92d63cb1ef933ccd2b4b0cf16af0b76"),
      (24, gridHex% "9657fd7a1c3724b89e080b1f7c15c24a8ffe094f0dff5044b159cc934b5e3cc157cc60b4bbeea4bd98761cad375c735522b7de6f64e0"),
      (24, gridHex% "8e18eddd9a31e3d13f9bf9da4a9fa43b3fa111edbbf4e5b66fd2ec4d4e0e620ab911a2cd2bfdc841fbf06b7b44473a8fa0cb187baf33"),
      (24, gridHex% "e0b15e8f04e832a85beda09a9695414319b0cf41d468e3f1ac5ea1a2d6af17d4a81e3ec819e7bc21572dbce16819020a7ea8ae43402b"),
      (24, gridHex% "cceaf6aed55653820c1a3889166c3865e784a0c2d82b9eaf1b77e374ec8985f4534905139132406ba322a4ca5d2c8441786e2f7baa0d")]
    (by decide) (by decide) (by decide) (by decide) (by decide +kernel)

private theorem p2_64 : Covered 408944646 411041798 :=
  rows_sound (w := 1048576) table basis
    [(24, gridHex% "3ff8b3344f613f18263082e2aed7e5b39dee940034ea4a804c12d78a615fcb1fa32ae10bee95b5860888d0f0ce920fc5560cfb92e711")]
    (by decide) (by decide) (by decide) (by decide) (by decide +kernel)

theorem shard2 : Covered 274726918 411041798 :=
  (Covered.join (Covered.join (Covered.join p2_0 p2_8) (Covered.join p2_16 p2_24)) (Covered.join (Covered.join p2_32 p2_40) (Covered.join p2_48 (Covered.join p2_56 p2_64))))


end SmallGoldbach.Grid.MiniRows
