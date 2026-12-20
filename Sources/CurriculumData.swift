// 本文件由 scripts/gen_content.py 根据 scripts/content.json 自动生成，请勿手改。
// 修改课程内容请编辑 scripts/content.json，然后运行 python scripts/gen_content.py。
import Foundation

enum Curriculum {
    static let levels: [Level] = [
        Level(
            id: "l1",
            index: 1,
            title: "单韵母",
            subtitle: "a  o  e  i  u  ü",
            symbol: "a",
            palette: "sunrise",
            items: [
                SyllableItem(text: "a", word: "妈", audio: "s_l1_a"),
                SyllableItem(text: "o", word: "我", audio: "s_l1_o"),
                SyllableItem(text: "e", word: "鹅", audio: "s_l1_e"),
                SyllableItem(text: "i", word: "衣", audio: "s_l1_i"),
                SyllableItem(text: "u", word: "乌", audio: "s_l1_u"),
                SyllableItem(text: "ü", word: "鱼", audio: "s_l1_v"),
            ],
            introAudio: "intro_l1",
            tip: "单韵母一共六个，发音时嘴巴的形状从头到尾都不变。",
            questions: [
                Question(
                    id: "l1_1",
                    prompt: "“妈”的韵母是哪一个？",
                    display: "妈",
                    displayMode: .char,
                    promptAudio: "q_l1_1",
                    options: ["a", "o", "e", "u"],
                    correct: "a",
                    explanation: "mā，韵母是 a，嘴巴张得最大。",
                    explanationAudio: "e_l1_1"
                ),
                Question(
                    id: "l1_2",
                    prompt: "“鹅”的韵母是哪一个？",
                    display: "鹅",
                    displayMode: .char,
                    promptAudio: "q_l1_2",
                    options: ["o", "e", "i", "ü"],
                    correct: "e",
                    explanation: "é，韵母是 e，嘴巴扁扁的。",
                    explanationAudio: "e_l1_2"
                ),
                Question(
                    id: "l1_3",
                    prompt: "“鱼”的韵母是哪一个？",
                    display: "鱼",
                    displayMode: .char,
                    promptAudio: "q_l1_3",
                    options: ["i", "u", "ü", "a"],
                    correct: "ü",
                    explanation: "yú，写成 yu，其实读 ü，两点藏起来了。",
                    explanationAudio: "e_l1_3"
                ),
                Question(
                    id: "l1_4",
                    prompt: "“五”是第几声？",
                    display: "五",
                    displayMode: .char,
                    promptAudio: "q_l1_4",
                    options: ["第一声", "第二声", "第三声", "第四声"],
                    correct: "第三声",
                    explanation: "wǔ 的调号是 ˇ，先降再升，是第三声。",
                    explanationAudio: "e_l1_4"
                ),
                Question(
                    id: "l1_5",
                    prompt: "“衣”的韵母是哪一个？",
                    display: "衣",
                    displayMode: .char,
                    promptAudio: "q_l1_5",
                    options: ["i", "u", "ü", "e"],
                    correct: "i",
                    explanation: "yī，写成 yi，读音还是 i。",
                    explanationAudio: "e_l1_5"
                ),
                Question(
                    id: "l1_6",
                    prompt: "“我”的韵母是哪一个？",
                    display: "我",
                    displayMode: .char,
                    promptAudio: "q_l1_6",
                    options: ["o", "e", "u", "a"],
                    correct: "o",
                    explanation: "wǒ，嘴巴圆圆的，韵母是 o。",
                    explanationAudio: "e_l1_6"
                )
            ]
        ),
        Level(
            id: "l2",
            index: 2,
            title: "声母 b p m f",
            subtitle: "b  p  m  f",
            symbol: "b",
            palette: "amber",
            items: [
                SyllableItem(text: "b", word: "爸", audio: "s_l2_b"),
                SyllableItem(text: "p", word: "坡", audio: "s_l2_p"),
                SyllableItem(text: "m", word: "妈", audio: "s_l2_m"),
                SyllableItem(text: "f", word: "飞", audio: "s_l2_f"),
            ],
            introAudio: "intro_l2",
            tip: "声母发音要又轻又短，读的时候不要拖长音。",
            questions: [
                Question(
                    id: "l2_1",
                    prompt: "“爸”的声母是哪一个？",
                    display: "爸",
                    displayMode: .char,
                    promptAudio: "q_l2_1",
                    options: ["b", "p", "d", "m"],
                    correct: "b",
                    explanation: "bà，b 像数字 6，右下半圆。",
                    explanationAudio: "e_l2_1"
                ),
                Question(
                    id: "l2_2",
                    prompt: "“坡”的声母是哪一个？",
                    display: "坡",
                    displayMode: .char,
                    promptAudio: "q_l2_2",
                    options: ["p", "b", "q", "f"],
                    correct: "p",
                    explanation: "pō，p 像一面小旗。",
                    explanationAudio: "e_l2_2"
                ),
                Question(
                    id: "l2_3",
                    prompt: "“飞”的声母是哪一个？",
                    display: "飞",
                    displayMode: .char,
                    promptAudio: "q_l2_3",
                    options: ["f", "t", "h", "p"],
                    correct: "f",
                    explanation: "fēi，f 像一根拐棍。",
                    explanationAudio: "e_l2_3"
                ),
                Question(
                    id: "l2_4",
                    prompt: "“妈”的声母是哪一个？",
                    display: "妈",
                    displayMode: .char,
                    promptAudio: "q_l2_4",
                    options: ["m", "n", "b", "w"],
                    correct: "m",
                    explanation: "mā，m 像两个门洞。",
                    explanationAudio: "e_l2_4"
                ),
                Question(
                    id: "l2_5",
                    prompt: "下面哪个是 b？",
                    display: "",
                    displayMode: .none,
                    promptAudio: "q_l2_5",
                    options: ["b", "d", "p", "q"],
                    correct: "b",
                    explanation: "右下半圆 b b b，b 的肚子在右边。",
                    explanationAudio: "e_l2_5"
                ),
                Question(
                    id: "l2_6",
                    prompt: "“笔”的声母是哪一个？",
                    display: "笔",
                    displayMode: .char,
                    promptAudio: "q_l2_6",
                    options: ["b", "d", "p", "m"],
                    correct: "b",
                    explanation: "bǐ，b 的肚子在右边，右下半圆。",
                    explanationAudio: "e_l2_6"
                )
            ]
        ),
        Level(
            id: "l3",
            index: 3,
            title: "声母 d t n l",
            subtitle: "d  t  n  l",
            symbol: "d",
            palette: "coral",
            items: [
                SyllableItem(text: "d", word: "大", audio: "s_l3_d"),
                SyllableItem(text: "t", word: "兔", audio: "s_l3_t"),
                SyllableItem(text: "n", word: "牛", audio: "s_l3_n"),
                SyllableItem(text: "l", word: "梨", audio: "s_l3_l"),
            ],
            introAudio: "intro_l3",
            tip: "b、d、p、q 长得像，记住肚子朝哪边，就不会认错。",
            questions: [
                Question(
                    id: "l3_1",
                    prompt: "“大”的声母是哪一个？",
                    display: "大",
                    displayMode: .char,
                    promptAudio: "q_l3_1",
                    options: ["d", "t", "b", "g"],
                    correct: "d",
                    explanation: "dà，左下半圆 d d d。",
                    explanationAudio: "e_l3_1"
                ),
                Question(
                    id: "l3_2",
                    prompt: "“兔”的声母是哪一个？",
                    display: "兔",
                    displayMode: .char,
                    promptAudio: "q_l3_2",
                    options: ["t", "f", "d", "n"],
                    correct: "t",
                    explanation: "tù，t 像一把小雨伞。",
                    explanationAudio: "e_l3_2"
                ),
                Question(
                    id: "l3_3",
                    prompt: "“牛”的声母是哪一个？",
                    display: "牛",
                    displayMode: .char,
                    promptAudio: "q_l3_3",
                    options: ["n", "l", "m", "r"],
                    correct: "n",
                    explanation: "niú，n 像一个门洞。",
                    explanationAudio: "e_l3_3"
                ),
                Question(
                    id: "l3_4",
                    prompt: "“梨”的声母是哪一个？",
                    display: "梨",
                    displayMode: .char,
                    promptAudio: "q_l3_4",
                    options: ["l", "n", "r", "d"],
                    correct: "l",
                    explanation: "lí，l 像一根小筷子。",
                    explanationAudio: "e_l3_4"
                ),
                Question(
                    id: "l3_5",
                    prompt: "下面哪个是 d？",
                    display: "",
                    displayMode: .none,
                    promptAudio: "q_l3_5",
                    options: ["d", "b", "p", "q"],
                    correct: "d",
                    explanation: "左下半圆 d d d，d 的肚子在左边。",
                    explanationAudio: "e_l3_5"
                ),
                Question(
                    id: "l3_6",
                    prompt: "“踢”的声母是哪一个？",
                    display: "踢",
                    displayMode: .char,
                    promptAudio: "q_l3_6",
                    options: ["t", "d", "f", "l"],
                    correct: "t",
                    explanation: "tī，t 像一把小雨伞。",
                    explanationAudio: "e_l3_6"
                )
            ]
        ),
        Level(
            id: "l4",
            index: 4,
            title: "声母 g k h j q x",
            subtitle: "g  k  h  j  q  x",
            symbol: "g",
            palette: "mint",
            items: [
                SyllableItem(text: "g", word: "哥", audio: "s_l4_g"),
                SyllableItem(text: "k", word: "课", audio: "s_l4_k"),
                SyllableItem(text: "h", word: "花", audio: "s_l4_h"),
                SyllableItem(text: "j", word: "鸡", audio: "s_l4_j"),
                SyllableItem(text: "q", word: "气球", audio: "s_l4_q"),
                SyllableItem(text: "x", word: "西瓜", audio: "s_l4_x"),
            ],
            introAudio: "intro_l4",
            tip: "j、q、x 和 ü 相拼时，ü 的两点要去掉。",
            questions: [
                Question(
                    id: "l4_1",
                    prompt: "“哥”的声母是哪一个？",
                    display: "哥",
                    displayMode: .char,
                    promptAudio: "q_l4_1",
                    options: ["g", "k", "h", "j"],
                    correct: "g",
                    explanation: "gē，g 像数字 9 少一竖。",
                    explanationAudio: "e_l4_1"
                ),
                Question(
                    id: "l4_2",
                    prompt: "“课”的声母是哪一个？",
                    display: "课",
                    displayMode: .char,
                    promptAudio: "q_l4_2",
                    options: ["k", "g", "h", "q"],
                    correct: "k",
                    explanation: "kè，k 的嘴巴朝右张开。",
                    explanationAudio: "e_l4_2"
                ),
                Question(
                    id: "l4_3",
                    prompt: "“花”的声母是哪一个？",
                    display: "花",
                    displayMode: .char,
                    promptAudio: "q_l4_3",
                    options: ["h", "f", "k", "n"],
                    correct: "h",
                    explanation: "huā，h 像一把小椅子。",
                    explanationAudio: "e_l4_3"
                ),
                Question(
                    id: "l4_4",
                    prompt: "“鸡”的声母是哪一个？",
                    display: "鸡",
                    displayMode: .char,
                    promptAudio: "q_l4_4",
                    options: ["j", "q", "x", "g"],
                    correct: "j",
                    explanation: "jī，j 下面有个弯钩。",
                    explanationAudio: "e_l4_4"
                ),
                Question(
                    id: "l4_5",
                    prompt: "“气”的声母是哪一个？",
                    display: "气",
                    displayMode: .char,
                    promptAudio: "q_l4_5",
                    options: ["q", "j", "x", "p"],
                    correct: "q",
                    explanation: "qì，q 像数字 9，肚子在左边。",
                    explanationAudio: "e_l4_5"
                ),
                Question(
                    id: "l4_6",
                    prompt: "“西”的声母是哪一个？",
                    display: "西",
                    displayMode: .char,
                    promptAudio: "q_l4_6",
                    options: ["x", "s", "q", "j"],
                    correct: "x",
                    explanation: "xī，x 像一个叉叉。",
                    explanationAudio: "e_l4_6"
                )
            ]
        ),
        Level(
            id: "l5",
            index: 5,
            title: "平舌和翘舌",
            subtitle: "z  c  s   zh  ch  sh  r",
            symbol: "zh",
            palette: "ocean",
            items: [
                SyllableItem(text: "z", word: "字", audio: "s_l5_z"),
                SyllableItem(text: "c", word: "草", audio: "s_l5_c"),
                SyllableItem(text: "s", word: "丝", audio: "s_l5_s"),
                SyllableItem(text: "zh", word: "蜘蛛", audio: "s_l5_zh"),
                SyllableItem(text: "ch", word: "吃", audio: "s_l5_ch"),
                SyllableItem(text: "sh", word: "十", audio: "s_l5_sh"),
                SyllableItem(text: "r", word: "日", audio: "s_l5_r"),
            ],
            introAudio: "intro_l5",
            tip: "平舌音舌尖放平，翘舌音舌尖翘起来；读的时候可以摸摸下巴感受一下。",
            questions: [
                Question(
                    id: "l5_1",
                    prompt: "“字”的声母是哪一个？",
                    display: "字",
                    displayMode: .char,
                    promptAudio: "q_l5_1",
                    options: ["z", "zh", "c", "s"],
                    correct: "z",
                    explanation: "zì，z 是平舌音，舌头放平。",
                    explanationAudio: "e_l5_1"
                ),
                Question(
                    id: "l5_2",
                    prompt: "“吃”的声母是哪一个？",
                    display: "吃",
                    displayMode: .char,
                    promptAudio: "q_l5_2",
                    options: ["ch", "c", "sh", "zh"],
                    correct: "ch",
                    explanation: "chī，ch 是翘舌音，舌尖翘起来。",
                    explanationAudio: "e_l5_2"
                ),
                Question(
                    id: "l5_3",
                    prompt: "“十”的声母是哪一个？",
                    display: "十",
                    displayMode: .char,
                    promptAudio: "q_l5_3",
                    options: ["sh", "s", "zh", "ch"],
                    correct: "sh",
                    explanation: "shí，sh 是翘舌音，舌尖翘起来。",
                    explanationAudio: "e_l5_3"
                ),
                Question(
                    id: "l5_4",
                    prompt: "“草”的声母是哪一个？",
                    display: "草",
                    displayMode: .char,
                    promptAudio: "q_l5_4",
                    options: ["c", "ch", "z", "s"],
                    correct: "c",
                    explanation: "cǎo，c 是平舌音，舌头放平。",
                    explanationAudio: "e_l5_4"
                ),
                Question(
                    id: "l5_5",
                    prompt: "“丝”的声母是哪一个？",
                    display: "丝",
                    displayMode: .char,
                    promptAudio: "q_l5_5",
                    options: ["s", "sh", "c", "z"],
                    correct: "s",
                    explanation: "sī，s 是平舌音，像春蚕吐丝。",
                    explanationAudio: "e_l5_5"
                ),
                Question(
                    id: "l5_6",
                    prompt: "下面哪个是翘舌音？",
                    display: "",
                    displayMode: .none,
                    promptAudio: "q_l5_6",
                    options: ["z", "c", "s", "zh"],
                    correct: "zh",
                    explanation: "zh、ch、sh 后面都带 h，r 也是翘舌音；读的时候舌尖翘起来。",
                    explanationAudio: "e_l5_6"
                )
            ]
        ),
        Level(
            id: "l6",
            index: 6,
            title: "复韵母（一）",
            subtitle: "ai  ei  ui  ao  ou  iu",
            symbol: "ai",
            palette: "berry",
            items: [
                SyllableItem(text: "ai", word: "白", audio: "s_l6_ai"),
                SyllableItem(text: "ei", word: "北", audio: "s_l6_ei"),
                SyllableItem(text: "ui", word: "水", audio: "s_l6_ui"),
                SyllableItem(text: "ao", word: "好", audio: "s_l6_ao"),
                SyllableItem(text: "ou", word: "手", audio: "s_l6_ou"),
                SyllableItem(text: "iu", word: "牛", audio: "s_l6_iu"),
            ],
            introAudio: "intro_l6",
            tip: "复韵母是一个整体，读的时候从前面的音一口气滑到后面的音，中间不要断开。",
            questions: [
                Question(
                    id: "l6_1",
                    prompt: "“白”的韵母是哪一个？",
                    display: "白",
                    displayMode: .char,
                    promptAudio: "q_l6_1",
                    options: ["ai", "ei", "ui", "ao"],
                    correct: "ai",
                    explanation: "bái，从 a 滑到 i，一口气读成 ai。",
                    explanationAudio: "e_l6_1"
                ),
                Question(
                    id: "l6_2",
                    prompt: "“北”的韵母是哪一个？",
                    display: "北",
                    displayMode: .char,
                    promptAudio: "q_l6_2",
                    options: ["ei", "ai", "ie", "ui"],
                    correct: "ei",
                    explanation: "běi，从 e 滑到 i，读成 ei。",
                    explanationAudio: "e_l6_2"
                ),
                Question(
                    id: "l6_3",
                    prompt: "“水”的韵母是哪一个？",
                    display: "水",
                    displayMode: .char,
                    promptAudio: "q_l6_3",
                    options: ["ui", "iu", "ei", "ie"],
                    correct: "ui",
                    explanation: "shuǐ，u 和 i 挨在一起，读成 ui。",
                    explanationAudio: "e_l6_3"
                ),
                Question(
                    id: "l6_4",
                    prompt: "“好”的韵母是哪一个？",
                    display: "好",
                    displayMode: .char,
                    promptAudio: "q_l6_4",
                    options: ["ao", "ou", "ai", "iu"],
                    correct: "ao",
                    explanation: "hǎo，从 a 滑到 o，读成 ao。",
                    explanationAudio: "e_l6_4"
                ),
                Question(
                    id: "l6_5",
                    prompt: "“手”的韵母是哪一个？",
                    display: "手",
                    displayMode: .char,
                    promptAudio: "q_l6_5",
                    options: ["ou", "ao", "iu", "ui"],
                    correct: "ou",
                    explanation: "shǒu，从 o 滑到 u，读成 ou。",
                    explanationAudio: "e_l6_5"
                ),
                Question(
                    id: "l6_6",
                    prompt: "“牛”的韵母是哪一个？",
                    display: "牛",
                    displayMode: .char,
                    promptAudio: "q_l6_6",
                    options: ["iu", "ui", "ou", "ao"],
                    correct: "iu",
                    explanation: "niú，从 i 滑到 u，读成 iu。",
                    explanationAudio: "e_l6_6"
                )
            ]
        ),
        Level(
            id: "l7",
            index: 7,
            title: "复韵母（二）",
            subtitle: "ie  üe  er  an  en  in  un  ün",
            symbol: "ie",
            palette: "grape",
            items: [
                SyllableItem(text: "ie", word: "叶", audio: "s_l7_ie"),
                SyllableItem(text: "üe", word: "雪", audio: "s_l7_ve"),
                SyllableItem(text: "er", word: "耳", audio: "s_l7_er"),
                SyllableItem(text: "an", word: "山", audio: "s_l7_an"),
                SyllableItem(text: "en", word: "门", audio: "s_l7_en"),
                SyllableItem(text: "in", word: "心", audio: "s_l7_in"),
                SyllableItem(text: "un", word: "春", audio: "s_l7_un"),
                SyllableItem(text: "ün", word: "云", audio: "s_l7_vn"),
            ],
            introAudio: "intro_l7",
            tip: "üe 里的 ü 遇到 j、q、x 要去掉两点；er 是个特别的韵母，不跟声母相拼。",
            questions: [
                Question(
                    id: "l7_1",
                    prompt: "“叶”的韵母是哪一个？",
                    display: "叶",
                    displayMode: .char,
                    promptAudio: "q_l7_1",
                    options: ["ie", "üe", "ei", "er"],
                    correct: "ie",
                    explanation: "yè 写成 ye，读音是 ie，从 i 滑向 e。",
                    explanationAudio: "e_l7_1"
                ),
                Question(
                    id: "l7_2",
                    prompt: "“雪”的韵母是哪一个？",
                    display: "雪",
                    displayMode: .char,
                    promptAudio: "q_l7_2",
                    options: ["üe", "ie", "ue", "er"],
                    correct: "üe",
                    explanation: "xuě 写成 xue，韵母是 üe；ü 遇到 j、q、x 要去掉两点。",
                    explanationAudio: "e_l7_2"
                ),
                Question(
                    id: "l7_3",
                    prompt: "“耳”的韵母是哪一个？",
                    display: "耳",
                    displayMode: .char,
                    promptAudio: "q_l7_3",
                    options: ["er", "e", "ai", "r"],
                    correct: "er",
                    explanation: "ěr，er 很特别，不跟声母相拼，自己就是一个音。",
                    explanationAudio: "e_l7_3"
                ),
                Question(
                    id: "l7_4",
                    prompt: "“山”的韵母是哪一个？",
                    display: "山",
                    displayMode: .char,
                    promptAudio: "q_l7_4",
                    options: ["an", "en", "in", "un"],
                    correct: "an",
                    explanation: "shān，先发 a，舌尖再抵住上牙床，读 an。",
                    explanationAudio: "e_l7_4"
                ),
                Question(
                    id: "l7_5",
                    prompt: "“门”的韵母是哪一个？",
                    display: "门",
                    displayMode: .char,
                    promptAudio: "q_l7_5",
                    options: ["en", "eng", "in", "un"],
                    correct: "en",
                    explanation: "mén，先发 e，舌尖再抵住上牙床，读 en。",
                    explanationAudio: "e_l7_5"
                ),
                Question(
                    id: "l7_6",
                    prompt: "“云”的韵母是哪一个？",
                    display: "云",
                    displayMode: .char,
                    promptAudio: "q_l7_6",
                    options: ["ün", "un", "en", "ing"],
                    correct: "ün",
                    explanation: "yún 写成 yun，其实是 ün，两点藏起来了。",
                    explanationAudio: "e_l7_6"
                )
            ]
        ),
        Level(
            id: "l8",
            index: 8,
            title: "后鼻韵母",
            subtitle: "ang  eng  ing  ong",
            symbol: "ang",
            palette: "sky",
            items: [
                SyllableItem(text: "ang", word: "羊", audio: "s_l8_ang"),
                SyllableItem(text: "eng", word: "风", audio: "s_l8_eng"),
                SyllableItem(text: "ing", word: "星", audio: "s_l8_ing"),
                SyllableItem(text: "ong", word: "红", audio: "s_l8_ong"),
            ],
            introAudio: "intro_l8",
            tip: "前鼻韵母舌尖抵住上牙床，后鼻韵母舌根抬起、声音往鼻子后面走。",
            questions: [
                Question(
                    id: "l8_1",
                    prompt: "“风”的韵母是哪一个？",
                    display: "风",
                    displayMode: .char,
                    promptAudio: "q_l8_1",
                    options: ["eng", "en", "ong", "ing"],
                    correct: "eng",
                    explanation: "fēng，从 e 滑到 ng，读 eng，声音往鼻子后面走。",
                    explanationAudio: "e_l8_1"
                ),
                Question(
                    id: "l8_2",
                    prompt: "“星”的韵母是哪一个？",
                    display: "星",
                    displayMode: .char,
                    promptAudio: "q_l8_2",
                    options: ["ing", "in", "eng", "ong"],
                    correct: "ing",
                    explanation: "xīng，从 i 滑到 ng，读 ing。",
                    explanationAudio: "e_l8_2"
                ),
                Question(
                    id: "l8_3",
                    prompt: "“红”的韵母是哪一个？",
                    display: "红",
                    displayMode: .char,
                    promptAudio: "q_l8_3",
                    options: ["ong", "eng", "ang", "en"],
                    correct: "ong",
                    explanation: "hóng，从 o 滑到 ng，读 ong。",
                    explanationAudio: "e_l8_3"
                ),
                Question(
                    id: "l8_4",
                    prompt: "“羊”的韵母是哪一个？",
                    display: "羊",
                    displayMode: .char,
                    promptAudio: "q_l8_4",
                    options: ["ang", "an", "ong", "en"],
                    correct: "ang",
                    explanation: "yáng，从 a 滑到 ng，读 ang。",
                    explanationAudio: "e_l8_4"
                ),
                Question(
                    id: "l8_5",
                    prompt: "下面哪个是后鼻音？",
                    display: "",
                    displayMode: .none,
                    promptAudio: "q_l8_5",
                    options: ["an", "en", "in", "ang"],
                    correct: "ang",
                    explanation: "带 ng 的是后鼻音；an、en、in 都是前鼻音。",
                    explanationAudio: "e_l8_5"
                ),
                Question(
                    id: "l8_6",
                    prompt: "“灯”的韵母是哪一个？",
                    display: "灯",
                    displayMode: .char,
                    promptAudio: "q_l8_6",
                    options: ["eng", "en", "ing", "ang"],
                    correct: "eng",
                    explanation: "dēng，从 e 滑到 ng，读 eng。",
                    explanationAudio: "e_l8_6"
                )
            ]
        ),
        Level(
            id: "l9",
            index: 9,
            title: "整体认读音节",
            subtitle: "zhi  chi  shi  ri  …  ying",
            symbol: "zhi",
            palette: "gold",
            items: [
                SyllableItem(text: "zhi", word: "纸", audio: "s_l9_zhi"),
                SyllableItem(text: "chi", word: "吃", audio: "s_l9_chi"),
                SyllableItem(text: "shi", word: "十", audio: "s_l9_shi"),
                SyllableItem(text: "ri", word: "日", audio: "s_l9_ri"),
                SyllableItem(text: "zi", word: "字", audio: "s_l9_zi"),
                SyllableItem(text: "ci", word: "词", audio: "s_l9_ci"),
                SyllableItem(text: "si", word: "四", audio: "s_l9_si"),
                SyllableItem(text: "yi", word: "衣", audio: "s_l9_yi"),
                SyllableItem(text: "wu", word: "乌", audio: "s_l9_wu"),
                SyllableItem(text: "yu", word: "鱼", audio: "s_l9_yu"),
                SyllableItem(text: "ye", word: "叶", audio: "s_l9_ye"),
                SyllableItem(text: "yue", word: "月", audio: "s_l9_yue"),
                SyllableItem(text: "yuan", word: "圆", audio: "s_l9_yuan"),
                SyllableItem(text: "yin", word: "音", audio: "s_l9_yin"),
                SyllableItem(text: "yun", word: "云", audio: "s_l9_yun"),
                SyllableItem(text: "ying", word: "鹰", audio: "s_l9_ying"),
            ],
            introAudio: "intro_l9",
            tip: "整体认读音节不用拼，看到就能一口读出来，一共有十六个。",
            questions: [
                Question(
                    id: "l9_1",
                    prompt: "“日”的拼音是哪一个？",
                    display: "日",
                    displayMode: .char,
                    promptAudio: "q_l9_1",
                    options: ["ri", "r", "yi", "zi"],
                    correct: "ri",
                    explanation: "rì，整体认读音节 ri，直接读出来，不用拼。",
                    explanationAudio: "e_l9_1"
                ),
                Question(
                    id: "l9_2",
                    prompt: "“月”的拼音是哪一个？",
                    display: "月",
                    displayMode: .char,
                    promptAudio: "q_l9_2",
                    options: ["yue", "ye", "üe", "yu"],
                    correct: "yue",
                    explanation: "yuè，整体认读音节 yue，直接读出来，不用拼。",
                    explanationAudio: "e_l9_2"
                ),
                Question(
                    id: "l9_3",
                    prompt: "“圆”的拼音是哪一个？",
                    display: "圆",
                    displayMode: .char,
                    promptAudio: "q_l9_3",
                    options: ["yuan", "yan", "yun", "ye"],
                    correct: "yuan",
                    explanation: "yuán，整体认读音节 yuan，直接读出来，不用拼。",
                    explanationAudio: "e_l9_3"
                ),
                Question(
                    id: "l9_4",
                    prompt: "“鹰”的拼音是哪一个？",
                    display: "鹰",
                    displayMode: .char,
                    promptAudio: "q_l9_4",
                    options: ["ying", "yin", "yeng", "ing"],
                    correct: "ying",
                    explanation: "yīng，后鼻音 ing 前面加上 y，整体认读音节 ying。",
                    explanationAudio: "e_l9_4"
                ),
                Question(
                    id: "l9_5",
                    prompt: "下面哪个是整体认读音节？",
                    display: "",
                    displayMode: .none,
                    promptAudio: "q_l9_5",
                    options: ["zh", "zhi", "ch", "sh"],
                    correct: "zhi",
                    explanation: "zhi 不用拼，张嘴就能读出来；zh 只是声母。",
                    explanationAudio: "e_l9_5"
                ),
                Question(
                    id: "l9_6",
                    prompt: "“音”的拼音是哪一个？",
                    display: "音",
                    displayMode: .char,
                    promptAudio: "q_l9_6",
                    options: ["yin", "ying", "in", "yi"],
                    correct: "yin",
                    explanation: "yīn，前鼻音 in 前面加上 y，整体认读音节 yin。",
                    explanationAudio: "e_l9_6"
                )
            ]
        ),
        Level(
            id: "l10",
            index: 10,
            title: "拼一拼",
            subtitle: "声母 + 韵母 = 一个音节",
            symbol: "拼",
            palette: "ember",
            items: [],
            introAudio: "intro_l10",
            tip: "拼读口诀：前音轻短后音重，两音相连猛一碰。比如：b — ā → bā。",
            questions: [
                Question(
                    id: "l10_1",
                    prompt: "拼一拼，读什么？",
                    display: "b — ā → ？",
                    displayMode: .equation,
                    promptAudio: "q_l10_1",
                    options: ["bā", "pā", "bá", "bǎ"],
                    correct: "bā",
                    explanation: "b 和 ā 拼在一起，读 bā，第一声平平的。",
                    explanationAudio: "e_l10_1"
                ),
                Question(
                    id: "l10_2",
                    prompt: "拼一拼，读什么？",
                    display: "m — ā → ？",
                    displayMode: .equation,
                    promptAudio: "q_l10_2",
                    options: ["mā", "má", "mǎ", "mà"],
                    correct: "mā",
                    explanation: "m 和 ā 拼在一起，读 mā，第一声。",
                    explanationAudio: "e_l10_2"
                ),
                Question(
                    id: "l10_3",
                    prompt: "拼一拼，读什么？",
                    display: "x — ǐ → ？",
                    displayMode: .equation,
                    promptAudio: "q_l10_3",
                    options: ["xǐ", "xī", "xí", "xì"],
                    correct: "xǐ",
                    explanation: "x 和 ǐ 拼在一起，读 xǐ，第三声先降再升。",
                    explanationAudio: "e_l10_3"
                ),
                Question(
                    id: "l10_4",
                    prompt: "拼一拼，读什么？",
                    display: "j — ü → ？",
                    displayMode: .equation,
                    promptAudio: "q_l10_4",
                    options: ["jū", "qū", "jù", "zū"],
                    correct: "jū",
                    explanation: "j 和 ü 相拼，ü 去掉两点，读 jū。",
                    explanationAudio: "e_l10_4"
                ),
                Question(
                    id: "l10_5",
                    prompt: "拼一拼，读什么？",
                    display: "zh — ōng → ？",
                    displayMode: .equation,
                    promptAudio: "q_l10_5",
                    options: ["zhōng", "zōng", "zhǒng", "chōng"],
                    correct: "zhōng",
                    explanation: "翘舌音 zh 和 ōng 相拼，读 zhōng。",
                    explanationAudio: "e_l10_5"
                ),
                Question(
                    id: "l10_6",
                    prompt: "拼一拼，读什么？",
                    display: "g — u — ā → ？",
                    displayMode: .equation,
                    promptAudio: "q_l10_6",
                    options: ["guā", "gā", "kuā", "guǎ"],
                    correct: "guā",
                    explanation: "声母 g、介母 u、韵母 ā，快速连读成 guā。",
                    explanationAudio: "e_l10_6"
                )
            ]
        )
    ]
}
