homeCfg=
{
	--可以建造和升级的建筑的数量
	canBuildNumber=44,
	--每个地块预设的建筑类型

--指挥中心等级与解锁的地块关系
pIndexArrayByLevel={[1]={1,8,9,11,14,15,16,17,18,19,20,101,102,103,104,105,106,107,108,109,110,111,112,113,114,115,116,117,118,120,121,122,123,124,125,126,127,128,129},[2]={21},[3]={2},[4]={7,22},[5]={3},[6]={4,23},[7]={6},[8]={24},[10]={46,25},[11]={5},[12]={26},[13]={12,13},[14]={27},[16]={28},[18]={29},[20]={47,30},[22]={31},[24]={32},[26]={33},[28]={34},[30]={48,35},[32]={36},[34]={37},[36]={38},[38]={39},[40]={49,40},[42]={41},[44]={42},[46]={43},[48]={44},[50]={50},[60]={51},},

--造船厂等级与解锁的舰队关系
pIndexArrayByTankFactoryLevel={
	[1]="a1", -- 1级解锁 轻型战列舰
	[4]="b1", -- 4级解锁 轻型潜艇
	[7]="c1",
	[10]="d1",
	[13]="a2",
	[16]="b2",
	[19]="c2",
	[22]="d2",

	[25]="a3",
	[28]="b3",
	[31]="c3",
	[34]="d3",
	[37]="a4",
	[40]="b4",
	[43]="c4",
	[46]="d4",
	[49]="a5",
	[52]="b5",
	[55]="c5",
	[58]="d5",
},

	buildingUnlock=
	{        
		[1]={bid=1,type=7,pos={755, 1700},effTb={s=1.8, x=159, y=27}},--主基地 指挥中心
		[2]={bid=2,type=5,pos={1265, 1675},effTb={s=0.9, x=101, y=0}},--水晶工厂  稀土工厂
		[3]={bid=3,type=8,pos={945, 1360},effTb={s=1, x=109, y=59}},--科研中心
		[4]={bid=4,type=10,pos={1130, 1640},effTb={s=0.8, x=78, y=12}},--仓库 先开启
		[5]={bid=5,type=10,pos={1230, 1590},effTb={s=0.8, x=78, y=12}},--仓库
		[6]={bid=6,type=9,pos={1060, 1750},effTb={s=0.9, x=95, y=0}},--道具厂 
		[7]={bid=7,type=15,pos={890, 1510},},--军团  公会
		[8]={bid=8,type=11,pos={575, 1210},},--异星科技   
		[9]={bid=9,type=12,pos={530, 1400},},--军事学院  英雄
		[10]={bid=10,type=13,pos={9999,9999},},--异星工厂 
		[11]={bid=11,type=6,pos={1260, 850},effTb={s=1.3, x=149, y=3}},--坦克工厂  造船厂
		[12]={bid=12,type=6,pos={965, 710},effTb={s=1.3, x=149, y=3}},--坦克工厂  造船厂
		
		[13]={bid=13,type=14,pos={730, 580},effTb={s=1.3, x=145, y=2}},--改装车间
		[14]={bid=14,type=16,pos={680, 1490},},--作战中心  司令部
		[15]={bid=15,type=17,pos={127, 414},},--地库    
        -- 资源地块
		[16]={bid=16,type={1,2,3},pos={2393, 1127},},--资源工厂  铝矿场
		[17]={bid=17,type={1,2,3},pos={2508, 1182},},--资源工厂  钛矿工厂
		[18]={bid=18,type={1,2,3},pos={2623, 1238},},--资源工厂
		[19]={bid=19,type={1,2,3},pos={2278, 1067},},--资源工厂  煤场
		[20]={bid=20,type={1,2,3},pos={2140, 880},},--资源工厂

		[21]={bid=21,type={1,2,3},pos={2263, 933},},--资源工厂
		[22]={bid=22,type={1,2,3},pos={2378, 996},},--资源工厂
		[23]={bid=23,type={1,2,3},pos={2490, 1053},},--资源工厂
		[24]={bid=24,type={1,2,3},pos={2605, 1116},},--资源工厂
		[25]={bid=25,type={1,2,3},pos={2723, 1171},},--资源工厂

		[26]={bid=26,type={1,2,3},pos={2838, 1232},},--资源工厂
		[27]={bid=27,type={1,2,3},pos={2250, 800},},--资源工厂
		[28]={bid=28,type={1,2,3},pos={2366, 865},},--资源工厂
		[29]={bid=29,type={1,2,3},pos={2490, 924},},--资源工厂
		[30]={bid=30,type={1,2,3},pos={2602, 985},},--资源工厂

		[31]={bid=31,type={1,2,3},pos={2728, 1047},},--资源工厂
		[32]={bid=32,type={1,2,3},pos={2836, 1110},},--资源工厂
		[33]={bid=33,type={1,2,3},pos={2371, 738},},--资源工厂
		[34]={bid=34,type={1,2,3},pos={2504, 810},},--资源工厂
		[35]={bid=35,type={1,2,3},pos={2623, 875},},--资源工厂

		[36]={bid=36,type={1,2,3},pos={2749, 940},},--资源工厂
		[37]={bid=37,type={1,2,3},pos={2863, 1002},},--资源工厂
		[38]={bid=38,type={1,2,3},pos={2503, 671},},--资源工厂
		[39]={bid=39,type={1,2,3},pos={2628, 744},},--资源工厂
		[40]={bid=40,type={1,2,3},pos={2741, 815},},--资源工厂
		
		[41]={bid=41,type={1,2,3},pos={2861, 868},},--资源工厂
		[42]={bid=42,type={1,2,3},pos={2637, 599},},--资源工厂
		[43]={bid=43,type={1,2,3},pos={2761, 675},},--资源工厂
		[44]={bid=44,type={1,2,3},pos={2868, 751},},--资源工厂
		[45]={bid=45,type={1,2,3},pos={2773, 529},},--资源工厂
        
        -- 油井
		[46]={bid=46,type=4,pos={1945, 435},},--钛矿工厂  石油工厂
		[47]={bid=47,type=4,pos={2075, 510},},--钛矿工厂
		[48]={bid=48,type=4,pos={2070, 360},},--钛矿工厂
		[49]={bid=49,type=4,pos={2190, 440},},--钛矿工厂
		[50]={bid=50,type=4,pos={2225, 290},},--钛矿工厂
		[51]={bid=51,type=4,pos={2355, 355},},--钛矿工厂

		[101]={bid=101,type=101,pos={710, 1240},}, --配件厂  
		[102]={bid=102,type=102,pos={1070, 1455},}, -- 远洋中心
		[103]={bid=103,type=103,pos={1090, 1555},}, -- 超级装备
		[104]={bid=104,type=104,pos={840, 1180},}, -- 异星武器
		[105]={bid=105,type=105,pos={1042,1279.5},}, -- 装甲矩阵
		[106]={bid=106,type=18,pos={671, 1062},}, -- 飞机场
		[107]={bid=107,type=107,pos={1890, 895},}, -- 超时空补给舰
		[108]={bid=108,type=108,pos={1200, 1360},}, -- 战争塑像
		[109]={bid=109,type=109,pos={445, 455},}, -- 大洋牛仔
		[110]={bid=110,type=110,pos={1813, 1430},}, -- 战争指挥部
		[111]={bid=111,type=111,pos={2030, 1385},}, -- AI部队
		[112]={bid=112,type=19,pos={1825, 1310},}, -- 精锐训练基地
		[113]={bid=113,type=113,pos={1758, 1690},}, -- 塔防
		[114]={bid=114,type=114,pos={2180, 1295},}, -- 平台战纪念碑
		[115]={bid=115,type=115,pos={465, 960},}, -- 火线补给
		[116]={bid=116,type=20,pos={1990, 1527},effTb={s=1.8, x=220, y=-20}},--战争飞艇
		[117]={bid=117,type=117,pos={2068.5, 1186},}, -- 阵势
		[118]={bid=118,type=118,pos={2238, 1460},}, -- 卫星情报站
		[120]={bid=120,type=120,pos={1614, 2048-913.5},}, -- 军旅宿舍
		[121]={bid=121,type=121,pos={366, 2048-574},}, -- 战争传记
		[122]={bid=122,type=122,pos={379, 2048-704},}, -- 灭世机甲
		[123]={bid=123,type=123,pos={2048+330, 1378.5},}, -- 天梯科技
		[124]={bid=124,type=124,pos={274.5, 2048-904},}, -- 战略中心
		[125]={bid=125,type=125,pos={125.5, 1070},}, -- 舰队编制
        [126]={bid=126,type=126,pos={2175, 1320},}, -- 海神雕像
		[127]={bid=127,type=21,pos={2048+475, 220}, effTb={s=1.3, x=145, y=145}}, -- 深海秘宝
		[128]={bid=128,type=128,pos={2048+800, 250}}, -- 船务制造厂
		[129]={bid=129,type=129,pos={320, 310}}, -- 战地孤岛
	},

--每个地块预设的建筑类型
indexForBuildType="7,5,8,10,10,9,15,11,12,13,6,6,14,16,17,1:2:3,1:2:3,1:2:3,1:2:3,1:2:3,1:2:3,1:2:3,1:2:3,1:2:3,1:2:3,4,4,4,4,4,4",


scoutConsume="20,40,92,136,192,252,324,408,504,608,724,850,1000,1150,1320,1510,1710,1930,2160,2420,2690,2980,3280,3610,3960,4330,4720,5130,5570,6020,6510,7020,7550,8100,8700,9300,9900,10600,11300,12000,12800,13600,14400,15200,16100,17000,18000,19000,20000,21000,22100,23300,24400,25600,26900,28100,29500,30800,32200,33700",

--每个地块在地图上的位置 新版
indexForBuildPositionNew="663:1000,1378:1054,596:733,769:1218,1038:1219,1134:1042,235:904,200:517,550:556,1000:789,838:431,1038:532,1239:631,900:871,250:600,415:816,222:718,632:815,523:761,328:663,220:610,116:556,921:858,738:761,632:705,435:608,330:555,223:501,1284:612,1177:555,1063:500,824:398,716:342,1147:237,1040:181,1391:553,1286:501,1176:447,932:342,824:288,1035:804,1254:299,1040:291,934:237,1144:859,428:203,540:258,538:150,646:203,758:148",

tankPosition={
    -- 战列舰
    [10001]={ sid="10001",homex="1380",homey="810",level=1},--"轻型坦克",
	[10002]={ sid="10002",homex="1495",homey="750",level=2},--"中型坦克",
	[10003]={ sid="10003",homex="1610",homey="690",level=3},--"重型坦克",
	[10004]={ sid="10004",homex="1725",homey="630",level=4},--"豹式坦克",
	[10005]={ sid="10005",homex="1840",homey="570",level=5},--"天启坦克",
    [10006]={ sid="10006",homex="307.5",homey="1692",level = 6},--依阿华级战列舰
    [10007]={ sid="10007",homex="311",homey="1168",level = 7},
    -- 潜艇
	[10011]={ sid="10011",homex="1140",homey="680",level=1},--"轻型#jianjiche#",
	[10012]={ sid="10012",homex="1255",homey="620",level=2},--"中型#jianjiche#",
	[10013]={ sid="10013",homex="1370",homey="560",level=3},--"重型#jianjiche#",
	[10014]={ sid="10014",homex="1485",homey="500",level=4},--"追猎者#jianjiche#",
	[10015]={ sid="10015",homex="1600",homey="440",level=5},--"猛虎#jianjiche#",
	[10016]={ sid="10016",homex="409.5",homey="1624",level = 6},--射手级潜艇
	[10017]={ sid="10017",homex="416",homey="1104",level = 7},

	--护卫舰
	[10021]={ sid="10021",homex="880",homey="540",level=1},--轻型#zixinghuopao#
	[10022]={ sid="10022",homex="995",homey="480",level=2},--中型#zixinghuopao#
	[10023]={ sid="10023",homex="1110",homey="420",level=3},--重型#zixinghuopao#
	[10024]={ sid="10024",homex="1225",homey="360",level=4},--野蜂#zixinghuopao#
	[10025]={ sid="10025",homex="1340",homey="300",level=5},--黑豹#zixinghuopao#
	[10026]={ sid="10026",homex="522.5",homey="1564",level = 6},--联盟级护卫舰
	[10027]={ sid="10027",homex="526",homey="1060",level = 7},
	-- 航母
	[10031]={ sid="10031",homex="605",homey="380",level=1},--"轻型#huojianche#",
	[10032]={ sid="10032",homex="720",homey="320",level=2},--"中型#huojianche#",
	[10033]={ sid="10033",homex="835",homey="260",level=3},--"重型#huojianche#",
	[10034]={ sid="10034",homex="950",homey="200",level=4},--"冰雹#huojianche#",
	[10035]={ sid="10035",homex="1065",homey="140",level=5},--"尖啸者#huojianche#",
    [10036]={ sid="10036",homex="645.5",homey="1503",level = 6},--中途岛级航空母舰
    [10037]={ sid="10037",homex="644",homey="998",level = 7},

    [10043]={ sid="10043",homex="981.5",homey="1593",level = 5.5},--"T-90"/战刀级护卫舰
    [10053]={ sid="10053",homex="636",homey="1760.5",level = 5.5},--"黑鹰"/部落级潜艇
    [10063]={ sid="10063",homex="864.5",homey="1647",level = 5.5},--"突击虎"/影卫级护卫舰
    [10073]={ sid="10073",homex="302.5",homey="1937.5",level = 5.5},--"鼠式坦克"/俾斯麦级战列舰

    [10082]={ sid="10082",homex="1222",homey="1471.5",level = 5.5},--"飓风火箭车"/辽宁级航空母舰
    [10093]={ sid="10093",homex="416.5",homey="1889",level = 5.5},--"T59/共和级战列舰",
    [10103]={ sid="10103",homex="1102",homey="1537",level = 5.5},--"挖掘机"/挖掘机（ 武装驳船 ）
    
    [10113]={ sid="10113",homex="752.5",homey="1707",level = 5.5},--"谢尔曼"/猎日级潜艇
    [10123]={ sid="10123",homex="528",homey="1817.5",level = 5.5},--"虎式战列舰"/铁公爵级战列舰

    [10044]={ sid="10044",homex="865.5",homey="1143",level = 6.5},--"T-99"/江卫级护卫舰
    [10054]={ sid="10054",homex="640.5",homey="1248",level = 6.5},--"秃鹫"/丁鲷级潜艇
    [10064]={ sid="10064",homex="972",homey="1088.5",level = 6.5},--战象/暴徒级护卫舰
    [10074]={ sid="10074",homex="326.5",homey="1419.5",level = 6.5},--"巨鼠"/提尔皮茨级战列舰

    [10083]={ sid="10083",homex="1093.5",homey="1027",level = 6.5},--"沙暴火箭车"/库兹涅佐夫级航母
    [10094]={ sid="10094",homex="416",homey="1356",level = 6.5},--59式/甘古特级战列舰
    [10114]={ sid="10114",homex="747",homey="1198",level = 6.5},--萤火虫/海妖级潜艇
    [10124]={ sid="10124",homex="534",homey="1304",level = 6.5},--"虎II式"/国王级战列舰

    [20153]={ sid="20153",homex="1340",homey="1411",level = 5.5},--大黄蜂级航母
    [20154]={ sid="20154",homex="1214",homey="964",level = 6.5},--胡蜂级航母

    [20155]={ sid="20155",homex="1186",homey="457",level = 7.5},--小鹰级航空母舰
    [10084]={ sid="10084",homex="1076",homey="522",level = 7.5},--戈尔什科夫级航母
    [10045]={ sid="10045",homex="850",homey="627",level = 7.5},--江凯级护卫舰
    [10075]={ sid="10075",homex="298.5",homey="903",level = 7.5},--兴登堡级战列舰

    [10095]={ sid="10095",homex="399.5",homey="851",level = 7.5},--黎赛留级战列舰
    [20055]={ sid="20055",homex="616.5",homey="746",level = 7.5},--重牙鲷级潜艇
    [20065]={ sid="20065",homex="960",homey="573",level = 7.5},--守卫级护卫舰
    [20115]={ sid="20115",homex="745",homey="690",level = 7.5},--食人鲨级潜艇
    [20125]={ sid="20125",homex="504.5",homey="803",level = 7.5},--凯撒级战列舰   

    [10163]={ sid="10163",homex="1460",homey="1355",level = 5.5},--"T-34E"/镇海号航母
    [10164]={ sid="10164",homex="1330",homey="910",level = 6.5},--"T-34E1"/墨尔本号航母
    [10165]={ sid="10165",homex="1320",homey="395",level = 7.5},--"T-34E2"/山东舰航母

	[10008]={ sid="10008",homex="325",homey="652",level = 8},--8级战列舰
    [10018]={ sid="10018",homex="430",homey="588",level = 8},--8级潜艇
    [10028]={ sid="10028",homex="560",homey="530",level = 8},--8级护卫舰
    [10038]={ sid="10038",homex="678",homey="468",level = 8},--8级航母
},

-- 主基地上的摆设，路灯和山洞等furnishings
furnishings={
	[1001]={bid=1001,type=1001,pos={1120,1868.5},}, --山洞
	[1002]={bid=1002,type=1002,pos={173, 1096.5},}, --路灯1
	[1003]={bid=1003,type=1002,pos={1056, 1778.5},}, --路灯2
	[1004]={bid=1004,type=1002,pos={934, 1683.5},}, --路灯3
	[1005]={bid=1005,type=1002,pos={798, 1575.5},}, --路灯4
	[1006]={bid=1006,type=1002,pos={652, 1467.5},}, --路灯5
	[1007]={bid=1007,type=1002,pos={374, 1248.5},}, --路灯6
	},                                                           

	-- 夜晚场景的灯光
	nightLights={
		-- 建筑上的灯光
		[1] = {x=1,y=28}, -- 铁矿
		[2] = {x=-20,y=18}, -- 铝矿
		[3] = {x=-11,y=15}, -- 钛矿
		[4] = {x=7,y=-12}, -- 石油
	 	[5] = {x=1241,y=1664}, -- 稀土
	 	[6011] = {x=1230,y=857}, -- 造船厂
	 	[6012] = {x=935,y=717}, -- 造船厂
	 	[7] = {x=716,y=1702}, -- 主基地
	 	[8] = {x=915,y=1345}, -- 科研中心
	 	[9] = {x=1057,y=1746}, -- 道具厂
	 	[1004] = {x=1125,y=1635}, -- 仓库
	 	[1005] = {x=1225,y=1586}, -- 仓库
	 	[12] = {x=521,y=1402}, -- 军事学院
	 	[14] = {x=702,y=580}, -- 改装厂
	 	[15] = {x=879,y=1497}, -- 军团
	 	[16] = {x=657,y=1463}, -- 作战中心
	 	[101] = {x=693, y=1240}, -- 配件
	 	[102] = {x=1045, y=1430}, -- 远洋中心
	 	[103] = {x=1084,y=1550}, -- 超级装备
	 	[11] = {x=545,y=1200}, -- 异星科技
	 	[104] = {x=851,y=1185}, -- 异星武器
	 	[105] = {x=1063,y=1289}, -- 装甲矩阵
	 	[18] = {x=671,y=1058}, -- 飞机场
	 	[107] = {x=1952,y=896}, -- 超时空补给舰
	 	[108] = {x=1200,y=1360}, -- 战争塑像
	 	[109] = {x=445,y=455}, -- 大洋牛仔
	 	[110] = {x=1813,y=1430}, -- 战争指挥部
	 	[111] = {x=2025, y=1390}, -- ai
	 	[19] = {x=1826,y=1308}, -- 精锐训练场灯光

	 	-- 路灯
	 	-- [212] = {x=163,y=747.5},
	 	-- [213] = {x=1018,y=1282},
	 	-- [214] = {x=563.5,y=1809},
	 	-- [214.1] = {x=201.5,y=1628},
	 	--[215] = {x=343,y=1849.5},
	 	-- [216] = {x=583.5,y=1620},
	 	-- [217] = {x=161.5,y=382},
	 	-- [218] = {x=1592.5,y=1861.5},
	 	-- [219] = {x=1307,y=613},
	 	-- [219.1] = {x=1138,y=693},
	 	-- [219.2] = {x=976,y=776},
	 	-- [219.3] = {x=1058,y=494},
	 	-- [219.4] = {x=893,y=574},
	 	-- [219.5] = {x=725,y=655},
	 	-- [219.6] = {x=811,y=368},
	 	-- [219.7] = {x=647,y=449},
	 	-- [219.8] = {x=481,y=532},
	 	-- [220] = {x=754,y=1086.5},
	 	-- [221] = {x=1133.5,y=1522},
	 	[222] = {x=1304.5,y=1375},
	 	-- [223] = {x=1146,y=1601.5},
	 	-- [224] = {x=1690,y=953},
	 	-- [225] = {x=459,y=967.5},   
	 	-- [225.1] = {x=1038,y=1518.5},
	 	-- [225.2] = {x=1174,y=1657.5},
	 	-- [225.3] = {x=916,y=1825.5},
	 	-- [225.4] = {x=459,y=1137.5},
	 },

	-- 废墟图片配置 坐标位移配置
	ruins = {
		["2"]={pic=1,pos={1265-5.5, 1675-4.5},},--水晶工厂  稀土工厂
		["3"]={pic=2,pos={935-45, 1370-35},scale=0.8},--科研中心
		["4"]={pic=3,pos={1130-6, 1640-3.5},scale=0.9},--仓库 先开启
		["5"]={pic=3,pos={1230-6, 1590-3.5},scale=0.9},--仓库
		["6"]={pic=2,pos={1060-6, 1750-5.5},scale=0.9},--道具厂 		
		["7"]={pic=3,pos={890-26.5, 1510-21.5},scale=0.9},--军团  公会
		["8"]={pic=3,pos={575-41, 1210-52.5},},--异星科技   		
		-- ["9"]={pic=3,pos={215, 2048-692},},--军事学院  英雄		
		["11"]={pic=4,pos={1260, 850},},--坦克工厂  造船厂
		["12"]={pic=4,pos={965+2, 710-16},},--坦克工厂  造船厂
		["13"]={pic=4,pos={730-27, 580-16},},--改装车间
		-- ["14"]={pic=3,pos={409.5, 1499 },},--作战中心  司令部
		["101"]={pic=2,pos={710-26, 1240-2},}, --配件厂 
		["102"]={pic=3,pos={1070-30, 1455-31},scale=0.9}, -- 远洋中心
		["103"]={pic=1,pos={1090+9, 1555-21},}, -- 超级装备 
		["104"]={pic=2,pos={840-5, 1180-18.5},}, -- 异星武器
		["105"]={pic=2,pos={1042+25, 1279.5-10.5},}, -- 装甲矩阵
		["106"]={pic=2,pos={671-9,1062+5},}, -- 飞机场
		["107"]={pic=4,pos={1890-30, 895+40},}, -- 超时空补给舰
		["108"]={pic=3,pos={1200-1, 1360-19},}, -- 战争塑像
		["109"]={pic=4,pos={445, 455+33},}, -- 大洋牛仔
		["110"]={pic=3,pos={1813-6.5, 1430+4},scale=1.3}, -- 战争指挥部
		["111"]={pic=1,pos={2030-16, 1385-49},}, -- AI部队
		["112"]={pic=1,pos={1825-22, 1310-70},scale=0.9}, -- 精锐训练基地
		["116"]={pic=1,pos={1990, 1527},scale=1.3}, -- 战争飞艇
		["117"]={pic=3,pos={2064.5-10, 1186+2},scale=1.1}, -- 军阵
		["118"]={pic=3,pos={2238-8, 1460-30},scale=1.2}, -- 卫星情报站
		["120"]={pic=3,pos={1614-8, 2048-913.5-30},scale=1.2}, -- 卫星情报站
		["121"]={pic=3,pos={350, 2048-595},scale=1}, -- 战争传记
		["122"]={pic=1,pos={360, 2048-760},scale=1}, -- 灭世机甲
		["123"]={pic=3,pos={2048+315, 1360},scale=1}, -- 天梯科技
		["124"]={pic=1,pos={274.5, 2048-904 - 35},scale=1}, -- 战略中心
		["125"]={pic=3,pos={133, 997},}, -- 舰队编制
        ["126"]={pic=3,pos={2174, 1249},}, -- 海神雕像
		["127"]={pic=1,pos={2048+350, 450},}, -- 深海秘宝
		["128"]={pic=1,pos={2048+666, 450},}, -- 船务制造厂
		["129"]={pic=1,pos={445-85-70, 455-125-5},}, -- 战地孤岛
	},
}


function homeCfg:getBuildingPosById(id)
	return self.buildingUnlock[id]["pos"][1],self.buildingUnlock[id]["pos"][2]
end

function homeCfg:getTypeById(id)
	if type(self.buildingUnlock[id]["type"]) == "table" then
		return -1 -- 资源内矿 未建造之前type为-1
	else
		return self.buildingUnlock[id]["type"]
	end
end

-- 获取废墟配置
function homeCfg:getRuinsCfg(id)
	return self.ruins[tostring(id)]
end

-- 获取废墟图片
function homeCfg:getRuinsPicById(id)
	local cfg = self:getRuinsCfg(id)
	if cfg then
		return cfg["pic"]
	end
end

-- 获取废墟位移坐标
function homeCfg:getRuinsPosById(id)
	local cfg = self:getRuinsCfg(id)
	if cfg then
		return cfg["pos"]
	end
end

-- 获取废墟位移坐标
function homeCfg:getRuinsScaleById(id)
	local cfg = self:getRuinsCfg(id)
	if cfg then
		return cfg["scale"]
	end
end

-- 添加废墟图片
function homeCfg:getRuinsSp(id, parent, layerNum)
	local ruinsPic = self:getRuinsPicById(id)
	if ruinsPic then
		local ruinsSp = CCSprite:createWithSpriteFrameName("newGuide3_build_ruins"..ruinsPic..".png")

		local pos = homeCfg:getRuinsPosById(id)
		ruinsSp:setAnchorPoint(ccp(0.5,0.5))
        ruinsSp:setPosition(pos[1], pos[2])

        local scale = self:getRuinsScaleById(id)

        local xDiff = -20
        local yDiff1 = 31
        local yDiff2 = -10
        if ruinsPic == 2 then
        	xDiff = 0 - xDiff
        end

        if ruinsPic > 2 then
        	xDiff = -25
        	if scale then
        		yDiff1 = yDiff1 * scale
        		yDiff2 = yDiff2 * scale
        	end
        	if ruinsPic == 4 then
        		xDiff = -15
        		yDiff1 = yDiff1 * 1.2 + 25
        		yDiff2 = yDiff2 * 1.2 + 25
        	end
        end

        local wallSp1 = CCSprite:createWithSpriteFrameName("newGuide3_build_wall_"..(ruinsPic < 3 and 1 or 3).."_1.png")
    	wallSp1:setAnchorPoint(ccp(0.5, 0.5))
        wallSp1:setPosition(pos[1] + xDiff, pos[2] + yDiff1)
        wallSp1:setVisible(false)
        
        local wallSp2 = CCSprite:createWithSpriteFrameName("newGuide3_build_wall_"..(ruinsPic < 3 and 1 or 3).."_2.png")
    	wallSp2:setAnchorPoint(ccp(0.5, 0.5))
        wallSp2:setPosition(pos[1] + xDiff, pos[2] + yDiff2)
        wallSp2:setVisible(false)
        
        parent:addChild(wallSp1, layerNum)
        parent:addChild(ruinsSp, layerNum)
        parent:addChild(wallSp2, layerNum)

        if scale then
            ruinsSp:setScale(scale)
            wallSp1:setScale(scale)
			wallSp2:setScale(scale)
        end

        if ruinsPic == 4 then
        	wallSp1:setScale(1.2)
			wallSp2:setScale(1.2)
        end

		if ruinsPic == 2 then
			ruinsSp:setFlipX(true)
			wallSp1:setFlipX(true)
			wallSp2:setFlipX(true)
		end

		return ruinsSp, wallSp1, wallSp2
	end
end

-- 添加废墟冒火特效 添加塔吊动画
function homeCfg:getRuinsEffectSp(id, parent, layerNum, addTower)
	local ruinsPic = self:getRuinsPicById(id)
    if ruinsPic then

    	local pos = self:getRuinsPosById(id)

        local ruinsEffectSp = CCSprite:createWithSpriteFrameName("newGuide3_build_ruins"..(ruinsPic < 3 and 1 or 3).."_1.png")
        ruinsEffectSp:setAnchorPoint(ccp(0.5, 0.5))
        ruinsEffectSp:setPosition(pos[1], pos[2])
        parent:addChild(ruinsEffectSp, layerNum or 1)

        local scale = self:getRuinsScaleById(id)
        if scale then
            ruinsEffectSp:setScale(scale)
        end

        local fireAction = G_getImageSequenceAnimate("newGuide3_build_ruins"..(ruinsPic < 3 and 1 or 3).."_", 1, 10, 0.1, true)
        ruinsEffectSp:runAction(fireAction)

        local towerSp
        if addTower == true then
	        towerSp = CCSprite:createWithSpriteFrameName("newGuide3_build_tower0.png")
	        towerSp:setAnchorPoint(ccp(1, 0))
	        if ruinsPic < 3 then
		        towerSp:setPosition(ruinsEffectSp:getPositionX(), ruinsEffectSp:getPositionY() - 75)
		    else
		    	towerSp:setPosition(ruinsEffectSp:getPositionX() + 40, ruinsEffectSp:getPositionY() - 80)
		    end
	        towerSp:setVisible(false)
	        parent:addChild(towerSp, layerNum or 1)

	        local towerTopSp = CCSprite:createWithSpriteFrameName("newGuide3_build_tower1.png")
	        towerTopSp:setAnchorPoint(ccp(1, 0))
	        towerTopSp:setPosition(towerSp:getContentSize().width + 12, towerSp:getContentSize().height - 30)
	        towerSp:addChild(towerTopSp)

	        local towerAction = G_getImageSequenceAnimate("newGuide3_build_tower", 1, 7, 0.3)
	        local towerActionReverse = towerAction:reverse()
	        towerTopSp:runAction(CCRepeatForever:create(G_getActionSequence({towerAction, CCDelayTime:create(1.2), towerActionReverse})))
		end

        if ruinsPic == 2 then
        	ruinsEffectSp:setFlipX(true)
        	if towerSp then
	        	towerSp:setPosition(ruinsEffectSp:getPositionX() + 25, ruinsEffectSp:getPositionY() - 85)
	        end
        end

        return ruinsEffectSp, towerSp
    end
end
