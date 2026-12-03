crazyTankGuideCfg=
{
	--关卡解锁
	[168]={stepId=168,clickRect=nil,hasCloseBtn=true,hasPanel=true,panlePos=ccp(10,600),delayTime=0.2,clickToNext=false, crazytankPanel = true, useFinger=true, toStepId=169, emit = true, event="crazytank.guide.type5", sync=0},--点关卡
	[169]={stepId=169,clickRect=nil,hasCloseBtn=true,hasPanel=true,panlePos=ccp(10,600),delayTime=0.2,clickToNext=true, crazytankPanel = true, useFinger=true, toStepId=170},--说句话
	[170]={stepId=170,clickRect=nil,hasCloseBtn=true,hasPanel=true,panlePos=ccp(10,600),delayTime=0.2,clickToNext=false, crazytankPanel = true, useFinger=true, toStepId=nil},--点攻击
	--挑战
	[171]={stepId=171,clickRect=nil,hasCloseBtn=true,hasPanel=true,panlePos=ccp(10,600),delayTime=0.2,clickToNext=false, crazytankPanel = true, useFinger=true, toStepId=172, emit = true, sync=0},--点挑战
	[172]={stepId=172,clickRect=nil,hasCloseBtn=true,hasPanel=true,panlePos=ccp(10,250),delayTime=0.2,clickToNext=true, crazytankPanel = true, useFinger=true, toStepId=173},--说句话
	[173]={stepId=173,clickRect=nil,hasCloseBtn=true,hasPanel=true,panlePos=ccp(10,300),delayTime=0.2,clickToNext=false, crazytankPanel = true, useFinger=true, toStepId=nil},--点攻击
	--军衔
	[174]={stepId=174,clickRect=nil,hasCloseBtn=true,hasPanel=true,panlePos=ccp(10,600),delayTime=0.2,clickToNext=false, crazytankPanel = true, useFinger=true, toStepId=175, emit = true, sync=0},--点军衔
	[175]={stepId=175,clickRect=nil,hasCloseBtn=true,hasPanel=true,panlePos=ccp(10,600),delayTime=0.2,clickToNext=true, crazytankPanel = true, useFinger=true, toStepId=176},--说句话
	[176]={stepId=176,clickRect=nil,hasCloseBtn=true,hasPanel=true,panlePos=ccp(10,600),delayTime=0.2,clickToNext=false,crazytankPanel = true, useFinger=true, toStepId=nil},--点领取
	--竞技场
	[177]={stepId=177,clickRect=nil,hasCloseBtn=true,hasPanel=true,panlePos=ccp(10,600),delayTime=0.2,clickToNext=false, crazytankPanel = true, useFinger=true, toStepId=178, emit = true, event="crazytank.guide.type15", sync=0},--竞技场入口
	[178]={stepId=178,clickRect=nil,hasCloseBtn=true,hasPanel=true,panlePos=ccp(10,600),delayTime=0.2,clickToNext=false,crazytankPanel = true, useFinger=true, toStepId=179 },--点竞技场列表里的竞技场
	[179]={stepId=179,clickRect=nil,hasCloseBtn=true,hasPanel=true,panlePos=ccp(10,600),delayTime=0.2,clickToNext=true, crazytankPanel = true, useFinger=true, toStepId=180},--说句话
	[180]={stepId=180,clickRect=nil,hasCloseBtn=true,hasPanel=true,panlePos=ccp(10,600),delayTime=0.2,clickToNext=false,crazytankPanel = true, useFinger=true, toStepId=276},--点挑战
	-- [181]={stepId=181,clickRect=nil,hasCloseBtn=true,hasPanel=true,panlePos=ccp(10,600),delayTime=0.2,clickToNext=true, crazytankPanel = true, useFinger=true, toStepId=276},--一个描述
	
	--寻宝
	[182]={stepId=182,clickRect=nil,hasCloseBtn=true,hasPanel=true,panlePos=ccp(10,600),delayTime=0.2,clickToNext=false, crazytankPanel = true, useFinger=true, toStepId=183, emit = true,  sync=0},--点寻宝
	[183]={stepId=183,clickRect=nil,hasCloseBtn=true,hasPanel=true,panlePos=ccp(10,110),delayTime=0.2,clickToNext=false, crazytankPanel = true, useFinger=true, toStepId=184 },--点大奖
	[184]={stepId=184,clickRect=nil,hasCloseBtn=true,hasPanel=true,panlePos=ccp(10,200),delayTime=0.2,clickToNext=true, crazytankPanel = true, useFinger=true, toStepId=185 },--说句话
	[185]={stepId=185,clickRect=nil,hasCloseBtn=true,hasPanel=true,panlePos=ccp(10,300),delayTime=0.2,clickToNext=false, crazytankPanel = true, useFinger=true, toStepId=186 },--点关闭
	[186]={stepId=186,clickRect=nil,hasCloseBtn=true,hasPanel=true,panlePos=ccp(10,400),delayTime=0.2,clickToNext=false, crazytankPanel = true, useFinger=true, toStepId=nil },--点寻宝
	--飞艇
	[187]={stepId=187,clickRect=nil,hasCloseBtn=true,hasPanel=true,panlePos=ccp(10,650),delayTime=0.2,clickToNext=false, crazytankPanel = true, useFinger=true, toStepId=188, emit = true, event="crazytank.guide.type4", sync=0},--点飞艇
	[188]={stepId=188,clickRect=nil,hasCloseBtn=true,hasPanel=true,panlePos=ccp(10,100),delayTime=0.2,clickToNext=false, crazytankPanel = true, useFinger=true, toStepId=189 },--点升级
	[189]={stepId=189,clickRect=nil,hasCloseBtn=true,hasPanel=true,panlePos=ccp(10,400),delayTime=0.2,clickToNext=false, crazytankPanel = true, useFinger=true, toStepId=190 },--点提升
	[190]={stepId=190,clickRect=nil,hasCloseBtn=true,hasPanel=true,panlePos=ccp(10,500),delayTime=0.2,clickToNext=false, crazytankPanel = true, useFinger=true, toStepId=191 },--点关闭
	[191]={stepId=191,clickRect=nil,hasCloseBtn=true,hasPanel=true,panlePos=ccp(10,100),delayTime=0.2,clickToNext=false, crazytankPanel = true, useFinger=true, toStepId=192 },--点飞艇
	[192]={stepId=192,clickRect=nil,hasCloseBtn=true,hasPanel=true,panlePos=ccp(10,400),delayTime=0.2,clickToNext=false, crazytankPanel = true, useFinger=true, toStepId=193 },--点更换
	[193]={stepId=193,clickRect=nil,hasCloseBtn=true,hasPanel=true,panlePos=ccp(10,650),delayTime=0.2,clickToNext=false, crazytankPanel = true, useFinger=true, toStepId=nil },--选飞艇
	--改装
	[194]={stepId=194,clickRect=nil,hasCloseBtn=true,hasPanel=true,panlePos=ccp(10,200),delayTime=0.2,clickToNext=false, crazytankPanel = true, useFinger=true, toStepId=195, emit = true, sync=0},
	[195]={stepId=195,clickRect=nil,hasCloseBtn=true,hasPanel=true,panlePos=ccp(10,650),delayTime=0.2,clickToNext=false, crazytankPanel = true, useFinger=true, toStepId=197},
	[197]={stepId=197,clickRect=nil,hasCloseBtn=true,hasPanel=true,panlePos=ccp(10,650),delayTime=0.2,clickToNext=false, crazytankPanel = true, useFinger=true, toStepId=198},
	[198]={stepId=198,clickRect=nil,hasCloseBtn=true,hasPanel=true,panlePos=ccp(10,300),delayTime=0.2,clickToNext=true, crazytankPanel = true, useFinger=true, toStepId=nil},
	--演武
	[199]={stepId=199,clickRect=nil,hasCloseBtn=true,hasPanel=true,panlePos=ccp(10,500),delayTime=0.2,clickToNext=false, crazytankPanel = true, useFinger=true, toStepId=281, emit = true, sync=0},
	[200]={stepId=200,clickRect=nil,hasCloseBtn=true,hasPanel=true,panlePos=ccp(10,500),delayTime=0.2,clickToNext=false, crazytankPanel = true, useFinger=true, toStepId=201},
	[201]={stepId=201,clickRect=nil,hasCloseBtn=true,hasPanel=true,panlePos=ccp(10,500),delayTime=0.2,clickToNext=false, crazytankPanel = true, useFinger=true, toStepId=202},
	[202]={stepId=202,clickRect=nil,hasCloseBtn=true,hasPanel=true,panlePos=ccp(10,500),delayTime=0.2,clickToNext=false, crazytankPanel = true, useFinger=true, toStepId=203},
	[203]={stepId=203,clickRect=nil,hasCloseBtn=true,hasPanel=true,panlePos=ccp(10,700),delayTime=0.2,clickToNext=false, crazytankPanel = true, useFinger=true, toStepId=204},
	[204]={stepId=204,clickRect=nil,hasCloseBtn=true,hasPanel=true,panlePos=ccp(10,500),delayTime=0.2,clickToNext=false, crazytankPanel = true, useFinger=true, toStepId=205},
	[205]={stepId=205,clickRect=nil,hasCloseBtn=true,hasPanel=true,panlePos=ccp(10,500),delayTime=0.2,clickToNext=true, crazytankPanel = true, useFinger=true, toStepId=nil},
	--任务
	[206]={stepId=206,clickRect=nil,hasCloseBtn=true,hasPanel=true,panlePos=ccp(10,600),delayTime=0.2,clickToNext=false, crazytankPanel = true, useFinger=true, toStepId=207, emit = true, sync=0},
	[207]={stepId=207,clickRect=nil,hasCloseBtn=true,hasPanel=true,panlePos=ccp(10,500),delayTime=0.2,clickToNext=true, crazytankPanel = true, useFinger=true, toStepId=nil},
	-- [208]={stepId=208,clickRect=nil,hasCloseBtn=true,hasPanel=true,panlePos=ccp(10,300),delayTime=0.2,clickToNext=false, crazytankPanel = true, useFinger=true, toStepId=nil},
	--将领
	[209]={stepId=209,clickRect=nil,hasCloseBtn=true,hasPanel=true,panlePos=ccp(10,150),delayTime=0.2,clickToNext=false, crazytankPanel = true, useFinger=true, toStepId=210, emit = true, sync=0},
	[210]={stepId=210,clickRect=nil,hasCloseBtn=true,hasPanel=true,panlePos=ccp(10,500),delayTime=0.2,clickToNext=true, crazytankPanel = true, useFinger=true, toStepId=211},
	[211]={stepId=211,clickRect=nil,hasCloseBtn=true,hasPanel=true,panlePos=ccp(10,560),delayTime=0.2,clickToNext=false, crazytankPanel = true, useFinger=true, toStepId=212},
	[212]={stepId=212,clickRect=nil,hasCloseBtn=true,hasPanel=true,panlePos=ccp(10,150),delayTime=0.2,clickToNext=false, crazytankPanel = true, useFinger=true, toStepId=213},
	[213]={stepId=213,clickRect=nil,hasCloseBtn=true,hasPanel=true,panlePos=ccp(10,500),delayTime=0.2,clickToNext=true, crazytankPanel = true, useFinger=true, toStepId=214},
	[214]={stepId=214,clickRect=nil,hasCloseBtn=true,hasPanel=true,panlePos=ccp(10,500),delayTime=0.2,clickToNext=false, crazytankPanel = true, useFinger=true, toStepId=215},
	[215]={stepId=215,clickRect=nil,hasCloseBtn=true,hasPanel=true,panlePos=ccp(10,500),delayTime=0.2,clickToNext=true, crazytankPanel = true, useFinger=true, toStepId=nil},
	--主线任务引导
	--bx
	[216]={stepId=216,clickRect=nil,hasCloseBtn=true,hasPanel=false,panlePos=ccp(10,500),delayTime=0.2,clickToNext=true, crazytankPanel = true, useFinger=true, noCircleEffect = true, toStepId=nil}, --bx 点箱子
	--lv
	[217]={stepId=217,clickRect=nil,hasCloseBtn=true,hasPanel=false,panlePos=ccp(10,500),delayTime=0.2,clickToNext=true, crazytankPanel = true, useFinger=true, noCircleEffect = true, toStepId=nil}, --lv 点箱子
	--ce
	[218]={stepId=218,clickRect=nil,hasCloseBtn=true,hasPanel=false,panlePos=ccp(10,500),delayTime=0.2,clickToNext=true, crazytankPanel = true, useFinger=true, noCircleEffect = true, toStepId=nil}, 
	--f1 r1
	[219]={stepId=219,clickRect=nil,hasCloseBtn=true,hasPanel=false,panlePos=ccp(10,500),delayTime=0.2,clickToNext=true, crazytankPanel = true, useFinger=true, noCircleEffect = true, toStepId=nil}, 
	[220]={stepId=220,clickRect=nil,hasCloseBtn=true,hasPanel=false,panlePos=ccp(10,500),delayTime=0.2,clickToNext=true, crazytankPanel = true, useFinger=true, noCircleEffect = true, toStepId=nil},
	-- [221]={stepId=221,clickRect=nil,hasCloseBtn=true,hasPanel=false,panlePos=ccp(10,500),delayTime=0.2,clickToNext=true, useFinger=true, noCircleEffect = true, toStepId=nil}, 
	--fe 
	[222]={stepId=222,clickRect=nil,hasCloseBtn=true,hasPanel=false,panlePos=ccp(10,500),delayTime=0.2,clickToNext=true, crazytankPanel = true, useFinger=true, noCircleEffect = true, toStepId=nil},
	--f1 p2 p3 p4
	[223]={stepId=223,clickRect=nil,hasCloseBtn=true,hasPanel=false,panlePos=ccp(10,500),delayTime=0.2,clickToNext=true, crazytankPanel = true, useFinger=true, noCircleEffect = true, toStepId=nil},
	[224]={stepId=224,clickRect=nil,hasCloseBtn=true,hasPanel=false,panlePos=ccp(10,500),delayTime=0.2,clickToNext=true, crazytankPanel = true, useFinger=true, noCircleEffect = true, toStepId=nil},
	-- [225]={stepId=225,clickRect=nil,hasCloseBtn=true,hasPanel=false,panlePos=ccp(10,500),delayTime=0.2,clickToNext=true, useFinger=true, noCircleEffect = true, toStepId=nil},
	--p1
	[226]={stepId=226,clickRect=nil,hasCloseBtn=true,hasPanel=false,panlePos=ccp(10,500),delayTime=0.2,clickToNext=true, crazytankPanel = true, useFinger=true, noCircleEffect = true, toStepId=nil},
	--p2
	[227]={stepId=227,clickRect=nil,hasCloseBtn=true,hasPanel=false,panlePos=ccp(10,500),delayTime=0.2,clickToNext=true, crazytankPanel = true, useFinger=true, noCircleEffect = true, toStepId=nil},
	[228]={stepId=228,clickRect=nil,hasCloseBtn=true,hasPanel=false,panlePos=ccp(10,500),delayTime=0.2,clickToNext=true, crazytankPanel = true, useFinger=true, noCircleEffect = true, toStepId=nil},
	[229]={stepId=229,clickRect=nil,hasCloseBtn=true,hasPanel=false,panlePos=ccp(10,500),delayTime=0.2,clickToNext=true, crazytankPanel = true, useFinger=true, noCircleEffect = true, toStepId=nil},
	-- f2
	[230]={stepId=230,clickRect=nil,hasCloseBtn=true,hasPanel=false,panlePos=ccp(10,500),delayTime=0.2,clickToNext=true, crazytankPanel = true, useFinger=true, noCircleEffect = true, toStepId=nil},
	[231]={stepId=231,clickRect=nil,hasCloseBtn=true,hasPanel=false,panlePos=ccp(10,500),delayTime=0.2,clickToNext=true, crazytankPanel = true, useFinger=true, noCircleEffect = true, toStepId=nil},
	[232]={stepId=232,clickRect=nil,hasCloseBtn=true,hasPanel=false,panlePos=ccp(10,500),delayTime=0.2,clickToNext=true, crazytankPanel = true, useFinger=true, noCircleEffect = true, toStepId=nil},
	-- cg
	[233]={stepId=233,clickRect=nil,hasCloseBtn=true,hasPanel=false,panlePos=ccp(10,500),delayTime=0.2,clickToNext=true, crazytankPanel = true, useFinger=true, noCircleEffect = true, toStepId=nil},
	[234]={stepId=234,clickRect=nil,hasCloseBtn=true,hasPanel=false,panlePos=ccp(10,500),delayTime=0.2,clickToNext=true, crazytankPanel = true, useFinger=true, noCircleEffect = true, toStepId=nil},
	--lb
	[235]={stepId=235,clickRect=nil,hasCloseBtn=true,hasPanel=false,panlePos=ccp(10,500),delayTime=0.2,clickToNext=true, crazytankPanel = true, useFinger=true, noCircleEffect = true, toStepId=nil},
	--bl
	[236]={stepId=236,clickRect=nil,hasCloseBtn=true,hasPanel=false,panlePos=ccp(10,500),delayTime=0.2,clickToNext=true, crazytankPanel = true, useFinger=true, noCircleEffect = true, toStepId=nil},
	[237]={stepId=237,clickRect=nil,hasCloseBtn=true,hasPanel=false,panlePos=ccp(10,500),delayTime=0.2,clickToNext=true, crazytankPanel = true, useFinger=true, noCircleEffect = true, toStepId=nil},
	--主线领奖
	[238]={stepId=238,clickRect=nil,hasCloseBtn=true,hasPanel=false,panlePos=ccp(10,500),delayTime=0.2,clickToNext=true, crazytankPanel = true, useFinger=true, noCircleEffect = true, toStepId=nil},
	--引导点宝箱
	[239]={stepId=239,clickRect=nil,hasCloseBtn=true,hasPanel=false,panlePos=ccp(10,500),delayTime=0.2,clickToNext=true, crazytankPanel = true, useFinger=true, noCircleEffect = true, toStepId=nil},
	--宝箱新的引导
	[240]={stepId=240,clickRect=nil,hasCloseBtn=true,hasPanel=true,panlePos=ccp(10,500),delayTime=0.2,clickToNext=true, crazytankPanel = true, useFinger=true, toStepId=241, sync=0},
	[241]={stepId=241,clickRect=nil,hasCloseBtn=true,hasPanel=true,panlePos=ccp(10,500),delayTime=0.2,clickToNext=false, crazytankPanel = true, useFinger=true, toStepId=242},
	[242]={stepId=242,clickRect=nil,hasCloseBtn=true,hasPanel=true,panlePos=ccp(10,500),delayTime=0.2,clickToNext=false, crazytankPanel = true, useFinger=true, toStepId=243},
	[243]={stepId=243,clickRect=nil,hasCloseBtn=true,hasPanel=true,panlePos=ccp(10,500),delayTime=0.2,clickToNext=false, crazytankPanel = true, useFinger=true, toStepId=244},
	[244]={stepId=244,clickRect=nil,hasCloseBtn=true,hasPanel=true,panlePos=ccp(10,500),delayTime=0.2,clickToNext=false, crazytankPanel = true, useFinger=true, toStepId=245},
	[245]={stepId=245,clickRect=nil,hasCloseBtn=true,hasPanel=true,panlePos=ccp(10,500),delayTime=0.2,clickToNext=false, crazytankPanel = true, useFinger=true, toStepId=246},
	[246]={stepId=246,clickRect=nil,hasCloseBtn=true,hasPanel=true,panlePos=ccp(10,500),delayTime=0.2,clickToNext=false, crazytankPanel = true, useFinger=true, toStepId=247},
	[247]={stepId=247,clickRect=nil,hasCloseBtn=true,hasPanel=true,panlePos=ccp(10,500),delayTime=0.2,clickToNext=true, crazytankPanel = true, useFinger=true, toStepId=248},
	[248]={stepId=248,clickRect=nil,hasCloseBtn=true,hasPanel=true,panlePos=ccp(10,500),delayTime=0.2,clickToNext=false, crazytankPanel = true, useFinger=true, toStepId=249},
	[249]={stepId=249,clickRect=nil,hasCloseBtn=true,hasPanel=true,panlePos=ccp(10,500),delayTime=0.2,clickToNext=false, crazytankPanel = true, useFinger=true, toStepId=250},
	[250]={stepId=250,clickRect=nil,hasCloseBtn=true,hasPanel=true,panlePos=ccp(10,650),delayTime=0.2,clickToNext=false, crazytankPanel = true, useFinger=true, toStepId=251},
	[251]={stepId=251,clickRect=nil,hasCloseBtn=true,hasPanel=true,panlePos=ccp(10,650),delayTime=0.2,clickToNext=true, crazytankPanel = true, useFinger=true, toStepId=nil},
	
	--关卡解锁 宠物
	[255]={stepId=255,clickRect=nil,hasCloseBtn=true,hasPanel=true,panlePos=ccp(10,650),delayTime=0.2,clickToNext=false, crazytankPanel = true, useFinger=true, toStepId=256, emit = true, sync=0},
	[256]={stepId=256,clickRect=nil,hasCloseBtn=true,hasPanel=true,panlePos=ccp(10,400),delayTime=0.2,clickToNext=false, crazytankPanel = true, useFinger=true, toStepId=257},--
	[257]={stepId=257,clickRect=nil,hasCloseBtn=true,hasPanel=true,panlePos=ccp(10,400),delayTime=0.2,clickToNext=false, crazytankPanel = true, useFinger=true, toStepId=258},--
	[258]={stepId=258,clickRect=nil,hasCloseBtn=true,hasPanel=true,panlePos=ccp(10,500),delayTime=0.2,clickToNext=true, crazytankPanel = true, useFinger=true, toStepId=259},--
	[259]={stepId=259,clickRect=nil,hasCloseBtn=true,hasPanel=true,panlePos=ccp(10,200),delayTime=0.2,clickToNext=true, crazytankPanel = true, emit = true, useFinger=true, toStepId=nil},--
	[260]={stepId=260,clickRect=nil,hasCloseBtn=true,hasPanel=true,panlePos=ccp(10,200),delayTime=0.2,clickToNext=true, crazytankPanel = true, emit = true,useFinger=true, toStepId=nil},--
	[261]={stepId=261,clickRect=nil,hasCloseBtn=true,hasPanel=true,panlePos=ccp(10,200),delayTime=0.2,clickToNext=false, crazytankPanel = true, useFinger=true, toStepId=262},--
	[262]={stepId=262,clickRect=nil,hasCloseBtn=true,hasPanel=true,panlePos=ccp(10,600),delayTime=0.2,clickToNext=false, crazytankPanel = true, useFinger=true, toStepId=263},--
	[263]={stepId=263,clickRect=nil,hasCloseBtn=true,hasPanel=true,panlePos=ccp(10,600),delayTime=0.2,clickToNext=true, crazytankPanel = true, useFinger=true, toStepId=nil},--
	[264]={stepId=264,clickRect=nil,hasCloseBtn=true,hasPanel=true,panlePos=ccp(10,600),delayTime=0.2,clickToNext=false, crazytankPanel = true, useFinger=true, toStepId=265},--
	[265]={stepId=265,clickRect=nil,hasCloseBtn=true,hasPanel=true,panlePos=ccp(10,600),delayTime=0.2,clickToNext=true, crazytankPanel = true, useFinger=true, toStepId=266},--
	[266]={stepId=266,clickRect=nil,hasCloseBtn=true,hasPanel=true,panlePos=ccp(10,600),delayTime=0.2,clickToNext=false, crazytankPanel = true, useFinger=true, toStepId=267},--
	[267]={stepId=267,clickRect=nil,hasCloseBtn=true,hasPanel=true,panlePos=ccp(10,600),delayTime=0.2,clickToNext=false, crazytankPanel = true, useFinger=true, toStepId=268},--
	[268]={stepId=268,clickRect=nil,hasCloseBtn=true,hasPanel=true,panlePos=ccp(10,600),delayTime=0.2,clickToNext=true, crazytankPanel = true, useFinger=true, toStepId=nil},--
	--战役
	[270]={stepId=270,clickRect=nil,hasCloseBtn=true,hasPanel=true,panlePos=ccp(10,600),delayTime=0.2,clickToNext=false, crazytankPanel = true, useFinger=true, toStepId=282, emit = true, sync=0},--
	[271]={stepId=271,clickRect=nil,hasCloseBtn=true,hasPanel=true,panlePos=ccp(10,600),delayTime=0.2,clickToNext=true, crazytankPanel = true, useFinger=true, toStepId=272},--
	[272]={stepId=272,clickRect=nil,hasCloseBtn=true,hasPanel=true,panlePos=ccp(10,600),delayTime=0.2,clickToNext=false, crazytankPanel = true, useFinger=true, toStepId=nil},--
	--改名
	[273]={stepId=273,clickRect=nil,hasCloseBtn=true,hasPanel=true,panlePos=ccp(10,600),delayTime=0.2,clickToNext=false, crazytankPanel = true, useFinger=true, toStepId=274, emit = true, sync=0},--
	[274]={stepId=274,clickRect=nil,hasCloseBtn=true,hasPanel=true,panlePos=ccp(10,300),delayTime=0.2,clickToNext=false, crazytankPanel = true, useFinger=true, toStepId=275},--
	[275]={stepId=275,clickRect=nil,hasCloseBtn=true,hasPanel=true,panlePos=ccp(10,600),delayTime=0.2,clickToNext=true, crazytankPanel = true, useFinger=true, toStepId=nil},--
	--竞技场挑战
	[276]={stepId=276,clickRect=nil,hasCloseBtn=true,hasPanel=true,panlePos=ccp(10,200),delayTime=0.2,clickToNext=false, crazytankPanel = true, useFinger=true, toStepId=nil},--
	--引导宝箱升级
	[252]={stepId=252,clickRect=nil,hasCloseBtn=true,hasPanel=true,panlePos=ccp(10,500),delayTime=0.2,clickToNext=false, crazytankPanel = true, useFinger=true, toStepId=253, emit = true, event="crazytank.guide.type31", sync=0},
	[253]={stepId=253,clickRect=nil,hasCloseBtn=true,hasPanel=true,panlePos=ccp(10,500),delayTime=0.2,clickToNext=false, crazytankPanel = true, useFinger=true, toStepId=254},
	[254]={stepId=254,clickRect=nil,hasCloseBtn=true,hasPanel=true,panlePos=ccp(10,500),delayTime=0.2,clickToNext=false, crazytankPanel = true, useFinger=true, toStepId=277},
	[277]={stepId=277,clickRect=nil,hasCloseBtn=true,hasPanel=true,panlePos=ccp(10,500),delayTime=0.2,clickToNext=false, crazytankPanel = true, useFinger=true, toStepId=278},
	[278]={stepId=278,clickRect=nil,hasCloseBtn=true,hasPanel=true,panlePos=ccp(10,500),delayTime=0.2,clickToNext=false, crazytankPanel = true, useFinger=true, toStepId=nil},
	--关卡
	[279]={stepId=279,clickRect=nil,hasCloseBtn=true,hasPanel=false,panlePos=ccp(10,300),delayTime=0.2,clickToNext=false, crazytankPanel = true, useFinger=true, toStepId=280},--引导关闭关卡界面

	 --联合利剑引导
	 [330]={stepId=330,toStepId=331,clickRect=nil,hasCloseBtn=true,hasPanel=true,panlePos=ccp(10,300),clickToNext=true,arrowDirect=4,showGirl=true,delayTime = 0.2,newRole = 1,lhljPanel = true},
	 [331]={stepId=331,toStepId=332,clickRect=nil,hasCloseBtn=true,hasPanel=true,panlePos=ccp(10,300),clickToNext=true,arrowDirect=4,showGirl=true,delayTime = 0.2,newRole = 1,lhljPanel = true},
	 --点击航母入口
	 [332]={stepId=332,toStepId=333,clickRect=CCRectMake(320 - 50,G_SH - 616,100,100),hasCloseBtn=true,hasPanel=true,panlePos=ccp(10,300),clickToNext=falsee,arrowDirect=4,showGirl=true,delayTime = 0.2,newRole = 1,lhljPanel = true},
	 --点击第一个航母
	 [333]={stepId=333,toStepId=334,clickRect=CCRectMake(G_SW/2-240, G_SH/2+150,100,100),hasCloseBtn=true,hasPanel=true,panlePos=ccp(10,300),clickToNext=false,arrowDirect=4,showGirl=true,delayTime = 0.2,newRole = 1,lhljPanel = true},
	 --点击上阵
	 [334]={stepId=334,toStepId=335,clickRect=CCRectMake(G_SW/2 - 50, G_SH/2-339,100,100),hasCloseBtn=true,hasPanel=true,panlePos=ccp(10,350),clickToNext=false,arrowDirect=4,showGirl=true,delayTime = 0.2,newRole = 1,lhljPanel = true},
	 --点击关闭航母界面
	 [335]={stepId=335,toStepId=336,clickRect=CCRectMake(G_SW/2+207,G_SH/2+385,100,100),hasCloseBtn=true,hasPanel=true,panlePos=ccp(10,300),clickToNext=false,arrowDirect=4,showGirl=true,delayTime = 0.2,newRole = 1,lhljPanel = true},
	 --指挥官,接下来我们需要尽快建造船只
	 [336]={stepId=336,toStepId=337,clickRect=nil,hasCloseBtn=true,hasPanel=true,panlePos=ccp(10,300),clickToNext=true,arrowDirect=4,showGirl=true,delayTime = 0.2,newRole = 1,lhljPanel = true},
	 --点击抽奖 
	 [337]={stepId=337,toStepId=nil,clickRect=CCRectMake(330 - 50,G_SH - 960,100,100),hasCloseBtn=true,hasPanel=true,panlePos=ccp(10,500),clickToNext=false,arrowDirect=4,showGirl=true,delayTime = 0.2,newRole = 1,lhljPanel = true},
	 --点击入港 
	 [338]={stepId=338,toStepId=nil,clickRect=CCRectMake(320 - 50,35,100,100),hasCloseBtn=true,hasPanel=true,panlePos=ccp(10,300),clickToNext=false,arrowDirect=4,showGirl=true,delayTime = 0.2,newRole = 1,lhljPanel = true},
	 --指引领取任务t1奖励
	 [351]={stepId=351,toStepId=nil,clickRect=CCRectMake(320 - 50,35,100,100),hasCloseBtn=true,hasPanel=true,panlePos=ccp(10,500),clickToNext=false,arrowDirect=4,showGirl=true,delayTime = 0.2,newRole = 1,lhljPanel = true},
	 --请上阵战舰
	 [339]={stepId=339,toStepId=340,clickRect=nil,hasCloseBtn=true,hasPanel=true,panlePos=ccp(10,300),clickToNext=true,arrowDirect=4,showGirl=true,delayTime = 0.2,newRole = 1,lhljPanel = true},
	 --点击1号战舰入口
	 [340]={stepId=340,toStepId=341,clickRect=CCRectMake(108 - 50, 605.50 - 50,100,100),hasCloseBtn=true,hasPanel=true,panlePos=ccp(10,100),clickToNext=false,arrowDirect=4,showGirl=true,delayTime = 0.2,newRole = 1,lhljPanel = true},
	 --点击选择1号战舰
	 [341]={stepId=341,toStepId=342,clickRect=CCRectMake(108 - 50, 366,100,100),hasCloseBtn=true,hasPanel=true,panlePos=ccp(10,50),clickToNext=false,arrowDirect=4,showGirl=true,delayTime = 0.2,newRole = 1,lhljPanel = true},
	 --上阵战舰
	 [342]={stepId=342,toStepId=nil,clickRect=CCRectMake(320 - 35, 5,100,100),hasCloseBtn=true,hasPanel=true,panlePos=ccp(10,300),clickToNext=false,arrowDirect=4,showGirl=true,delayTime = 0.3,newRole = 1,lhljPanel = true},
	 --指引领取任务t2奖励
	 [352]={stepId=352,toStepId=nil,clickRect=CCRectMake(320 - 35, 5,100,100),hasCloseBtn=true,hasPanel=true,panlePos=ccp(10,500),clickToNext=false,arrowDirect=4,showGirl=true,delayTime = 0.3,newRole = 1,lhljPanel = true},
	 --指引继续开箱
	 [353]={stepId=353,toStepId=nil,clickRect=CCRectMake(320 - 35, 5,100,100),hasCloseBtn=true,hasPanel=true,panlePos=ccp(10,500),clickToNext=false,arrowDirect=4,showGirl=true,delayTime = 0.3,newRole = 1,lhljPanel = true},
	 --开箱获得配件，指引装备
	 [354]={stepId=354,toStepId=nil,clickRect=CCRectMake(320 - 35, 5,100,100),hasCloseBtn=true,hasPanel=true,panlePos=ccp(10,300),clickToNext=false,arrowDirect=4,showGirl=true,delayTime = 0.3,newRole = 1,lhljPanel = true},
	 --指引继续开箱
	 [355]={stepId=355,toStepId=nil,clickRect=CCRectMake(320 - 35, 5,100,100),hasCloseBtn=true,hasPanel=true,panlePos=ccp(10,500),clickToNext=false,arrowDirect=4,showGirl=true,delayTime = 0.3,newRole = 1,lhljPanel = true},
	 --开箱获得战舰，指引入港
	 [356]={stepId=356,toStepId=nil,clickRect=CCRectMake(320 - 35, 5,100,100),hasCloseBtn=true,hasPanel=true,panlePos=ccp(10,300),clickToNext=false,arrowDirect=4,showGirl=true,delayTime = 0.3,newRole = 1,lhljPanel = true},
	 --指引继续开箱
	 -- [357]={stepId=357,toStepId=nil,clickRect=CCRectMake(320 - 35, 5,100,100),hasCloseBtn=true,hasPanel=true,panlePos=ccp(10,500),clickToNext=false,arrowDirect=4,showGirl=true,delayTime = 0.3,newRole = 1,lhljPanel = true},
	 -- --开箱获得配件，指引装备
	 -- [358]={stepId=358,toStepId=nil,clickRect=CCRectMake(320 - 35, 5,100,100),hasCloseBtn=true,hasPanel=true,panlePos=ccp(10,300),clickToNext=false,arrowDirect=4,showGirl=true,delayTime = 0.3,newRole = 1,lhljPanel = true},
	 --指引领取任务t3奖励
	 [359]={stepId=359,toStepId=nil,clickRect=CCRectMake(320 - 35, 5,100,100),hasCloseBtn=true,hasPanel=true,panlePos=ccp(10,500),clickToNext=false,arrowDirect=4,showGirl=true,delayTime = 0.3,newRole = 1,lhljPanel = true},
	 --任务t4出现，xx文本告知需要继续开箱完成任务，指引开箱
	 [360]={stepId=360,toStepId=nil,clickRect=CCRectMake(320 - 35, 5,100,100),hasCloseBtn=true,hasPanel=true,panlePos=ccp(10,500),clickToNext=false,arrowDirect=4,showGirl=true,delayTime = 0.3,newRole = 1,lhljPanel = true},
	 --开箱获得战舰，指引入港
	 -- [361]={stepId=361,toStepId=nil,clickRect=CCRectMake(320 - 35, 5,100,100),hasCloseBtn=true,hasPanel=true,panlePos=ccp(10,300),clickToNext=false,arrowDirect=4,showGirl=true,delayTime = 0.3,newRole = 1,lhljPanel = true},
	 -- --指引继续开箱
	 -- [362]={stepId=362,toStepId=nil,clickRect=CCRectMake(320 - 35, 5,100,100),hasCloseBtn=true,hasPanel=true,panlePos=ccp(10,500),clickToNext=false,arrowDirect=4,showGirl=true,delayTime = 0.3,newRole = 1,lhljPanel = true},
	 -- --开箱获得战舰，指引入港
	 -- [363]={stepId=363,toStepId=nil,clickRect=CCRectMake(320 - 35, 5,100,100),hasCloseBtn=true,hasPanel=true,panlePos=ccp(10,300),clickToNext=false,arrowDirect=4,showGirl=true,delayTime = 0.3,newRole = 1,lhljPanel = true},
	 -- --指引继续开箱
	 -- [364]={stepId=364,toStepId=nil,clickRect=CCRectMake(320 - 35, 5,100,100),hasCloseBtn=true,hasPanel=true,panlePos=ccp(10,500),clickToNext=false,arrowDirect=4,showGirl=true,delayTime = 0.3,newRole = 1,lhljPanel = true},
	 --开箱获得配件，指引装备
	 [365]={stepId=365,toStepId=nil,clickRect=CCRectMake(320 - 35, 5,100,100),hasCloseBtn=true,hasPanel=true,panlePos=ccp(10,300),clickToNext=false,arrowDirect=4,showGirl=true,delayTime = 0.3,newRole = 1,lhljPanel = true},
	 --指引领取任务t4奖励
	 [366]={stepId=366,toStepId=nil,clickRect=CCRectMake(320 - 35, 5,100,100),hasCloseBtn=true,hasPanel=true,panlePos=ccp(10,500),clickToNext=false,arrowDirect=4,showGirl=true,delayTime = 0.3,newRole = 1,lhljPanel = true},
 
	 --解锁对应功能
	 [343]={stepId=343,clickRect=CCRectMake(320 - 35, 5,100,100),hasCloseBtn=true,hasPanel=true,panlePos=ccp(10,300),clickToNext=false,arrowDirect=4,showGirl=true,toStepId=nil,delayTime = 0.2,newRole = 1,lhljPanel = true},
	 [344]={stepId=344,clickRect=CCRectMake(320 - 35, 5,100,100),hasCloseBtn=true,hasPanel=true,panlePos=ccp(10,300),clickToNext=false,arrowDirect=4,showGirl=true,toStepId=nil,delayTime = 0.2,newRole = 1,lhljPanel = true},
	 [345]={stepId=345,clickRect=CCRectMake(320 - 35, 5,100,100),hasCloseBtn=true,hasPanel=true,panlePos=ccp(10,300),clickToNext=false,arrowDirect=4,showGirl=true,toStepId=nil,delayTime = 0.2,newRole = 1,lhljPanel = true},
	 [346]={stepId=346,clickRect=CCRectMake(320 - 35, 5,100,100),hasCloseBtn=true,hasPanel=true,panlePos=ccp(10,300),clickToNext=false,arrowDirect=4,showGirl=true,toStepId=nil,delayTime = 0.2,newRole = 1,lhljPanel = true},
	 [347]={stepId=347,clickRect=CCRectMake(320 - 35, 5,100,100),hasCloseBtn=true,hasPanel=true,panlePos=ccp(10,300),clickToNext=false,arrowDirect=4,showGirl=true,toStepId=nil,delayTime = 0.2,newRole = 1,lhljPanel = true},
	 [348]={stepId=348,clickRect=CCRectMake(320 - 35, 5,100,100),hasCloseBtn=true,hasPanel=true,panlePos=ccp(10,300),clickToNext=false,arrowDirect=4,showGirl=true,toStepId=nil,delayTime = 0.2,newRole = 1,lhljPanel = true},
	 --解锁2号位置
	 [349]={stepId=349,toStepId=367,clickRect=CCRectMake(320 - 35, 5,100,100),hasCloseBtn=true,hasPanel=true,panlePos=ccp(10,80),clickToNext=false,arrowDirect=4,showGirl=true,delayTime = 0.2,newRole = 1,lhljPanel = true},
	 --点击选择1号战舰
	 [367]={stepId=367,toStepId=368,clickRect=CCRectMake(108 - 50, 366,100,100),hasCloseBtn=true,hasPanel=true,panlePos=ccp(10,50),clickToNext=false,arrowDirect=4,showGirl=true,delayTime = 0.2,newRole = 1,lhljPanel = true},
	 --上阵战舰
	 [368]={stepId=368,toStepId=nil,clickRect=CCRectMake(320 - 35, 5,100,100),hasCloseBtn=true,hasPanel=true,panlePos=ccp(10,300),clickToNext=false,arrowDirect=4,showGirl=true,delayTime = 0.3,newRole = 1,lhljPanel = true},
	 --指引领取任务t5奖励
	 [369]={stepId=369,toStepId=nil,clickRect=CCRectMake(320 - 35, 5,100,100),hasCloseBtn=true,hasPanel=true,panlePos=ccp(10,500),clickToNext=false,arrowDirect=4,showGirl=true,delayTime = 0.3,newRole = 1,lhljPanel = true},
	 --t7 任务完成之后弹出的面板
	 [370]={stepId=370,toStepId=nil,clickRect=nil,hasCloseBtn=true,hasPanel=true,panlePos=ccp(10,300),clickToNext=true,arrowDirect=4,showGirl=true,delayTime = 0.2,newRole = 1,lhljPanel = true},
	 
	 -- --解锁3号位置
	 -- [371]={stepId=371,toStepId=nil,clickRect=CCRectMake(320 - 35, 5,100,100),hasCloseBtn=true,hasPanel=true,panlePos=ccp(10,80),clickToNext=false,arrowDirect=4,showGirl=true,delayTime = 0.2,newRole = 1,lhljPanel = true},
	 -- --解锁4号位置
	 -- [372]={stepId=372,toStepId=nil,clickRect=CCRectMake(320 - 35, 5,100,100),hasCloseBtn=true,hasPanel=true,panlePos=ccp(10,80),clickToNext=false,arrowDirect=4,showGirl=true,delayTime = 0.2,newRole = 1,lhljPanel = true},
	 -- --解锁5号位置
	 -- [373]={stepId=373,toStepId=nil,clickRect=CCRectMake(320 - 35, 5,100,100),hasCloseBtn=true,hasPanel=true,panlePos=ccp(10,80),clickToNext=false,arrowDirect=4,showGirl=true,delayTime = 0.2,newRole = 1,lhljPanel = true},
	 -- --解锁6号位置
	 -- [374]={stepId=374,toStepId=nil,clickRect=CCRectMake(320 - 35, 5,100,100),hasCloseBtn=true,hasPanel=true,panlePos=ccp(10,80),clickToNext=false,arrowDirect=4,showGirl=true,delayTime = 0.2,newRole = 1,lhljPanel = true},
 
	 --出售
	 [350]={stepId=350,clickRect=CCRectMake(320 - 35, 5,100,100),hasCloseBtn=true,hasPanel=true,panlePos=ccp(10,200),clickToNext=false,arrowDirect=4,showGirl=true,toStepId=nil,delayTime = 0.2,newRole = 1,lhljPanel = true},
}
