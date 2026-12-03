otherGuideCfg=
{
	{stepId=1,clickRect=CCRectMake(35,275,150,150),hasCloseBtn=false,hasPanel=true,panlePos=ccp(10,G_VisibleSizeHeight/2),clickToNext=true,arrowDirect=4,arrowPos=ccp(350,345),delayTime=0.2,toStepId=nil,event="tank.addToWarehouse"},
	--将领授勋
	{stepId=2,clickRect=nil,hasCloseBtn=false,hasPanel=true,panlePos=ccp(10,G_VisibleSizeHeight-960),clickToNext=true,arrowDirect=1,arrowPos=ccp(G_VisibleSizeWidth - 120,G_VisibleSizeHeight-380),delayTime=0.2,toStepId=3,event="hero.openDialog"},
	{stepId=3,clickRect=nil,hasCloseBtn=false,hasPanel=true,panlePos=ccp(10,G_VisibleSizeHeight-960),clickToNext=true,arrowDirect=1,arrowPos=ccp(G_VisibleSizeWidth - 120,G_VisibleSizeHeight-380),delayTime=0.2,toStepId=4,event=nil},
	{stepId=4,clickRect=CCRectMake(442,G_VisibleSizeHeight-567,172,94),hasCloseBtn=false,hasPanel=true,panlePos=ccp(10,G_VisibleSizeHeight-960),clickToNext=true,arrowDirect=1,arrowPos=ccp(G_VisibleSizeWidth - 120,G_VisibleSizeHeight-380),delayTime=0.2,toStepId=nil,event=nil},
    {stepId=5,},--预留
    {stepId=6,},--预留
    {stepId=7,},--预留
    {stepId=8,},--预留
    {stepId=9,},--预留
	--名将寻访
	{stepId=10,clickRect=CCRectMake(G_VisibleSizeWidth - 212,G_VisibleSizeHeight-805,180,90),hasCloseBtn=false,hasPanel=true,panlePos=ccp(10,G_VisibleSizeHeight-500),clickToNext=false,arrowDirect=1,arrowPos=ccp(G_VisibleSizeWidth - 120,G_VisibleSizeHeight-610),delayTime=0.2,toStepId=11,event="hero.guidHeroTrial"},
	{stepId=11,clickRect=nil,hasCloseBtn=false,hasPanel=true,panlePos=ccp(10,G_VisibleSizeHeight-500),clickToNext=true,arrowDirect=1,arrowPos=ccp(0,0),delayTime=0.2,toStepId=12,event=nil},
	{stepId=12,clickRect=CCRectMake(G_VisibleSizeWidth - 197,10,180,90),hasCloseBtn=false,hasPanel=true,panlePos=ccp(10,360),clickToNext=true,arrowDirect=1,arrowPos=ccp(G_VisibleSizeWidth - 105,210),delayTime=0.2,toStepId=nil,event=nil},
    {stepId=13,},--预留
    {stepId=14,},--预留

	--异星武器引导
	{stepId=15,clickRect=CCRectMake(0,G_VisibleSizeHeight-300,G_VisibleSizeWidth,172),hasCloseBtn=true,hasPanel=true,panlePos=ccp(10,G_VisibleSizeHeight-600),clickToNext=false,arrowDirect=2,arrowPos=ccp(G_VisibleSizeWidth - 200,G_VisibleSizeHeight-420),delayTime=0.2,toStepId=16,event="hero.guidAlienWeapon"},
	{stepId=16,clickRect=nil,hasCloseBtn=true,hasPanel=true,panlePos=ccp(10,G_VisibleSizeHeight-500),clickToNext=true,arrowDirect=1,arrowPos=ccp(0,0),delayTime=0.2,toStepId=17,event=nil},
	{stepId=17,clickRect=CCRectMake(G_VisibleSizeWidth*0.5-90,G_VisibleSizeHeight-165,180,80),hasCloseBtn=true,hasPanel=true,panlePos=ccp(10,360),clickToNext=false,arrowDirect=2,arrowPos=ccp(G_VisibleSizeWidth*0.5,G_VisibleSizeHeight - 310),delayTime=0.2,toStepId=18,event=nil},
	{stepId=18,clickRect=CCRectMake(G_VisibleSizeWidth/2 - 90,35,180,90),hasCloseBtn=false,hasPanel=true,panlePos=ccp(10,360),clickToNext=true,arrowDirect=1,arrowPos=ccp(G_VisibleSizeWidth/2,250),delayTime=0.2,toStepId=nil,event=nil},

	-- 异星武器 神秘探索引导
	{stepId=19,clickRect=CCRectMake(58.5,G_isIphoneX() == true and 801 or G_VisibleSizeHeight-325,160,140),hasCloseBtn=true,hasPanel=true,panlePos=ccp(10,G_VisibleSizeHeight-850),clickToNext=false,arrowDirect=6,arrowPos=ccp(300,G_isIphoneX() == true and 686 or G_VisibleSizeHeight-450),delayTime=0.2,toStepId=20,event="alienWeapon.guid.explore"},
	{stepId=20,clickRect=CCRectMake(30,(G_VisibleSizeHeight-740)/2+420,190,175),hasCloseBtn=true,hasPanel=true,panlePos=ccp(10,G_VisibleSizeHeight-950),clickToNext=false,arrowDirect=6,arrowPos=ccp(G_VisibleSizeWidth/2,(G_VisibleSizeHeight-740)/2+320),delayTime=0.2,toStepId=21,event=nil},
	{stepId=21,clickRect=CCRectMake(G_VisibleSizeWidth/2-91,(G_VisibleSizeHeight-740)/2+28,180,95),hasCloseBtn=true,hasPanel=true,panlePos=ccp(10,G_VisibleSizeHeight-540),clickToNext=false,arrowDirect=1,arrowPos=ccp(G_VisibleSizeWidth/2,(G_VisibleSizeHeight-740)/2+230),delayTime=0.2,toStepId=22,event=nil},
	{stepId=22,clickRect=CCRectMake(G_VisibleSizeWidth - 300,G_VisibleSizeHeight==960 and 630 or G_VisibleSizeHeight-430,200,180),hasCloseBtn=true,hasPanel=true,panlePos=ccp(10,G_VisibleSizeHeight-850),clickToNext=false,arrowDirect=2,arrowPos=ccp(G_VisibleSizeWidth - 195,G_VisibleSizeHeight==960 and 540 or G_VisibleSizeHeight - 550),delayTime=0.2,toStepId=nil,event=nil},

	-- 异星武器 护航掠夺引导
	{stepId=23,clickRect=nil,hasCloseBtn=true,hasPanel=true,panlePos=ccp(10,G_VisibleSizeHeight-760),clickToNext=true,arrowDirect=6,arrowPos=ccp(300,G_VisibleSizeHeight-450),delayTime=0.2,toStepId=24,event="alienWeapon.guid.trade"},
	{stepId=24,clickRect=nil,hasCloseBtn=true,hasPanel=true,panlePos=ccp(10,G_VisibleSizeHeight-760),clickToNext=true,arrowDirect=6,arrowPos=ccp(G_VisibleSizeWidth/2,(G_VisibleSizeHeight-740)/2+320),delayTime=0.2,toStepId=25,event=nil},
	{stepId=25,clickRect=CCRectMake(G_VisibleSizeWidth/2-10,G_VisibleSizeHeight-176,G_VisibleSizeWidth/2+10,105),hasCloseBtn=true,hasPanel=true,panlePos=ccp(10,G_VisibleSizeHeight-620),clickToNext=false,arrowDirect=2,arrowPos=ccp(G_VisibleSizeWidth*3/4,G_VisibleSizeHeight-280),delayTime=0.2,toStepId=26,event=nil},
	{stepId=26,clickRect=nil,hasCloseBtn=true,hasPanel=true,panlePos=ccp(10,G_VisibleSizeHeight-760),clickToNext=true,arrowDirect=2,arrowPos=ccp(G_VisibleSizeWidth - 195,G_VisibleSizeHeight - 550),delayTime=0.2,toStepId=nil,event=nil},

	-- 装甲矩阵 开启引导
    {stepId=27},
	{stepId=28,clickRect=nil,hasCloseBtn=true,hasPanel=true,panlePos=ccp(10,G_VisibleSizeHeight-760),clickToNext=true,arrowDirect=6,arrowPos=ccp(G_VisibleSizeWidth/2,(G_VisibleSizeHeight-740)/2+320),delayTime=0.2,toStepId=29,event="guid.armor.start"},
	{stepId=29,clickRect=CCRectMake(72,0,170,70),hasCloseBtn=true,hasPanel=true,panlePos=ccp(10,G_VisibleSizeHeight-700),clickToNext=false,arrowDirect=1,arrowPos=ccp(165,276),delayTime=0.2,toStepId=30,event=nil},
	{stepId=30,clickRect=CCRectMake(G_VisibleSizeWidth*0.5-146,30,292,90),hasCloseBtn=true,hasPanel=true,panlePos=ccp(10,436),clickToNext=false,arrowDirect=1,arrowPos=ccp(G_VisibleSizeWidth/2,276),delayTime=0.2,toStepId=31,event=nil},
	{stepId=31,clickRect=CCRectMake(G_VisibleSizeWidth/2-240,155,180,90),hasCloseBtn=true,hasPanel=true,panlePos=ccp(9999,9999),clickToNext=false,arrowDirect=1,arrowPos=ccp(G_VisibleSizeWidth/2-150,360),delayTime=2.5,toStepId=32,event=nil},
	{stepId=32,clickRect=CCRectMake(G_VisibleSizeWidth-145,G_VisibleSizeHeight-90,150,95),hasCloseBtn=true,hasPanel=true,panlePos=ccp(10,G_VisibleSizeHeight-700),clickToNext=false,arrowDirect=3,arrowPos=ccp(G_VisibleSizeWidth-220,G_VisibleSizeHeight-170),delayTime=0.2,toStepId=33,event=nil},
	{stepId=33,clickRect=CCRectMake(G_VisibleSizeWidth/2+80,0,170,70),hasCloseBtn=true,hasPanel=true,panlePos=ccp(10,536),clickToNext=false,arrowDirect=1,arrowPos=ccp(G_VisibleSizeWidth/2+150,276),delayTime=0.2,toStepId=34,event=nil},
	{stepId=34,clickRect=nil,hasCloseBtn=true,hasPanel=true,panlePos=ccp(10,G_VisibleSizeHeight-760),clickToNext=true,arrowDirect=6,arrowPos=ccp(G_VisibleSizeWidth/2,(G_VisibleSizeHeight-740)/2+320),delayTime=0.2,toStepId=35,event=nil},
	{stepId=35,clickRect=nil,hasCloseBtn=true,hasPanel=true,panlePos=ccp(10,G_VisibleSizeHeight-760),clickToNext=true,arrowDirect=6,arrowPos=ccp(G_VisibleSizeWidth/2,(G_VisibleSizeHeight-740)/2+320),delayTime=0.2,toStepId=nil,event=nil},

	-- 夺海奇兵 教学引导  410-(G_VisibleSizeHeight<1136 and 63 or 0)
	{stepId=36,clickRect=CCRectMake(G_VisibleSizeWidth/2-10,G_isIphoneX() == true and 460 or (G_isIphone5() == true and 410 or 347) ,310,90),hasCloseBtn=true,hasPanel=true,panlePos=ccp(10,10),clickToNext=false,arrowDirect=2,arrowPos=ccp(G_VisibleSizeWidth*3/4,250),delayTime=0.2,toStepId=37,event="guid.killRace.start"},
	{stepId=37,clickRect=nil,hasCloseBtn=true,hasPanel=true,panlePos=ccp(10,G_VisibleSizeHeight-700),clickToNext=true,arrowDirect=1,arrowPos=ccp(0,0),delayTime=0.2,toStepId=38,event=nil},
	{stepId=38,clickRect=CCRectMake(G_VisibleSizeWidth-145,G_VisibleSizeHeight-90,150,95),hasCloseBtn=true,hasPanel=true,panlePos=ccp(10,G_VisibleSizeHeight-700),clickToNext=false,arrowDirect=3,arrowPos=ccp(G_VisibleSizeWidth-220,G_VisibleSizeHeight-170),delayTime=0.2,toStepId=39,event=nil},
	{stepId=39,clickRect=CCRectMake(G_VisibleSizeWidth/2-100,G_VisibleSizeHeight-440+(G_VisibleSizeHeight<1136 and 40 or 0),200,200),hasCloseBtn=true,hasPanel=true,panlePos=ccp(10,50),clickToNext=false,arrowDirect=2,arrowPos=ccp(G_VisibleSizeWidth/2,G_VisibleSizeHeight-555),delayTime=0.2,toStepId=40,event=nil},
	{stepId=40,clickRect=nil,hasCloseBtn=true,hasPanel=true,panlePos=ccp(10,G_VisibleSizeHeight-700),clickToNext=true,arrowDirect=1,arrowPos=ccp(0,0),delayTime=0.2,toStepId=41,event=nil},
	{stepId=41,clickRect=CCRectMake(G_VisibleSizeWidth-145,G_VisibleSizeHeight-90,150,95),hasCloseBtn=true,hasPanel=true,panlePos=ccp(10,G_VisibleSizeHeight-700),clickToNext=false,arrowDirect=3,arrowPos=ccp(G_VisibleSizeWidth-220,G_VisibleSizeHeight-170),delayTime=0.2,toStepId=42,event=nil},
	{stepId=42,clickRect=CCRectMake(G_VisibleSizeWidth/2-140,G_isIphoneX() == true and 175 or 150-(G_VisibleSizeHeight<1136 and 25 or 0),280,93),hasCloseBtn=true,hasPanel=true,panlePos=ccp(10,G_VisibleSizeHeight/2),clickToNext=true,arrowDirect=1,arrowPos=ccp(G_VisibleSizeWidth/2,G_isIphoneX() == true and 420 or 350),delayTime=0.2,toStepId=nil,event=nil},
     
    --领取关卡奖励
    -- 等待领取关卡奖励
    {stepId=43,clickRect=CCRectMake(-5,15,110,110),hasCloseBtn=true,hasPanel=true,panlePos=ccp(10,340+90),clickToNext=false,arrowDirect=1,arrowPos=ccp(50,210),toStepId=44,event="guid.challenge.reward"},
    -- 等待关闭关卡面板 
    {stepId=44,clickRect=CCRectMake(485,G_VisibleSizeHeight-101,165,100),hasCloseBtn=true,hasPanel=true,panlePos=ccp(10,486),clickToNext=false,arrowDirect=3,arrowPos=ccp(425,G_VisibleSizeHeight-161),toStepId=45},
    -- 等待点击角色信息区
    {stepId=45,clickRect=CCRectMake(-5,G_VisibleSizeHeight-171,130,175),hasCloseBtn=true,hasPanel=true,panlePos=ccp(10,G_VisibleSizeHeight-400),clickToNext=false,arrowDirect=6,arrowPos=ccp(200,G_VisibleSizeHeight-200),showGirl=0,toStepId=46},
    -- 等待点击“技能”页签
    {stepId=46,clickRect=CCRectMake(220,G_VisibleSizeHeight-176,200,110),hasCloseBtn=true,hasPanel=true,panlePos=ccp(10,G_VisibleSizeHeight<1136 and (G_VisibleSizeHeight-431) or 570),clickToNext=false,arrowDirect=2,arrowPos=ccp(320,G_VisibleSizeHeight-331),toStepId=47},
    --等待点击升级“命中”
    {stepId=47,clickRect=CCRectMake(484,G_VisibleSizeHeight-326,130,130),hasCloseBtn=true,hasPanel=true,panlePos=ccp(10,G_VisibleSizeHeight-670),clickToNext=false,arrowDirect=2,arrowPos=ccp(550, G_VisibleSizeHeight-400),toStepId=48},
    --等待关闭玩家信息面板
    {stepId=48,clickRect=CCRectMake(485,G_VisibleSizeHeight-101,165,100),hasCloseBtn=true,hasPanel=false,clickToNext=false,arrowDirect=3,arrowPos=ccp(425,G_VisibleSizeHeight-161),toStepId=49},
    --NPC对话
    {stepId=49,clickRect=CCRectMake(31,150,140,140),hasCloseBtn=false,hasPanel=true,panlePos=ccp(10,G_VisibleSizeHeight<1136 and 480 or 520),clickToNext=true,arrowDirect=1,arrowPos=ccp(101,380),toStepId=nil},
    --NPC对话
    {stepId=50,clickRect=nil,hasCloseBtn=false,hasPanel=true,panlePos=ccp(10,350),clickToNext=true,arrowDirect=1,arrowPos=nil,toStepId=nil},

    -- 异星宝石引导
    -- 点击进入宝石功能
    {stepId=51,clickRect=CCRectMake(30,G_VisibleSizeHeight-500,300,172),hasCloseBtn=true,hasPanel=true,panlePos=ccp(10,G_VisibleSizeHeight-850),clickToNext=false,arrowDirect=2,arrowPos=ccp(0,G_VisibleSizeHeight-600),toStepId=52,event="guid.alienStone.start"},
    -- NPC对话
    {stepId=52,clickRect=nil,hasCloseBtn=true,hasPanel=true,panlePos=ccp(10,G_VisibleSizeHeight-750),clickToNext=true,arrowDirect=3,arrowPos=ccp(425,G_VisibleSizeHeight<1136 and (G_VisibleSizeHeight-161) or 975),toStepId=53},
    -- 等待点击宝石合成页签
    {stepId=53,clickRect=CCRectMake(150,G_VisibleSizeHeight-155,180,74),hasCloseBtn=true,hasPanel=true,panlePos=ccp(10,G_VisibleSizeHeight-750),clickToNext=false,arrowDirect=2,arrowPos=ccp(240,G_VisibleSizeHeight-260),toStepId=54},
    -- NPC对话
    {stepId=54,clickRect=nil,hasCloseBtn=true,hasPanel=true,panlePos=ccp(10,G_VisibleSizeHeight-750),clickToNext=true,arrowDirect=2,arrowPos=ccp(320,G_VisibleSizeHeight-331),toStepId=55},
    -- 等待点击宝石转置页签
    {stepId=55,clickRect=CCRectMake(308,G_VisibleSizeHeight-155,180,74),hasCloseBtn=true,hasPanel=true,panlePos=ccp(10,G_VisibleSizeHeight-750),clickToNext=false,arrowDirect=2,arrowPos=ccp(400,G_VisibleSizeHeight-260),toStepId=56},
    -- NPC对话
    {stepId=56,clickRect=nil,hasCloseBtn=true,hasPanel=true,panlePos=ccp(10,G_VisibleSizeHeight-750),clickToNext=true,arrowDirect=3,arrowPos=ccp(425,G_VisibleSizeHeight-161),toStepId=57},
    -- 等待点击宝石商店页签
    {stepId=57,clickRect=CCRectMake(467,G_VisibleSizeHeight-155,175,74),hasCloseBtn=true,hasPanel=true,panlePos=ccp(10,G_VisibleSizeHeight-750),clickToNext=false,arrowDirect=2,arrowPos=ccp(560,G_VisibleSizeHeight-260),toStepId=58},
    -- NPC对话
    {stepId=58,clickRect=nil,hasCloseBtn=true,hasPanel=true,panlePos=ccp(10,G_VisibleSizeHeight-750),clickToNext=true,arrowDirect=1,arrowPos=ccp(425,G_VisibleSizeHeight-161),toStepId=nil},

    -- 大飞机引导
    -- 点击战机装配页签
    {stepId=59,clickRect=CCRectMake(G_VisibleSizeWidth-430,G_VisibleSizeHeight-170,220,95),hasCloseBtn=true,hasPanel=true,panlePos=ccp(10,G_VisibleSizeHeight-850),clickToNext=false,arrowDirect=2,arrowPos=ccp(G_VisibleSizeWidth/2,G_VisibleSizeHeight-300),delayTime=0.2,toStepId=60,event="guid.plane.start"},
    -- NPC对话
    {stepId=60,clickRect=nil,hasCloseBtn=true,hasPanel=true,panlePos=ccp(10,G_VisibleSizeHeight-750),clickToNext=true,arrowDirect=3,arrowPos=ccp(425,G_VisibleSizeHeight<1136 and (G_VisibleSizeHeight-161) or 975),toStepId=61},
    -- 指引技能获取界面
    {stepId=61,clickRect=CCRectMake(170,19,150,74),hasCloseBtn=true,hasPanel=true,panlePos=ccp(10,350),clickToNext=false,arrowDirect=1,arrowPos=ccp(240,190),toStepId=62},
    -- 指引点击抽奖按钮
    {stepId=62,clickRect=CCRectMake(G_VisibleSizeWidth/2+70,245,176,75),hasCloseBtn=true,hasPanel=true,panlePos=ccp(10,415),clickToNext=false,arrowDirect=1,arrowPos=ccp(G_VisibleSizeWidth/2+145,340),toStepId=63},
    -- 指引确定按钮
    {stepId=63,clickRect=CCRectMake(G_VisibleSizeWidth/2-88,107,176,86),hasCloseBtn=true,hasPanel=true,panlePos=ccp(10,400),clickToNext=false,arrowDirect=1,arrowPos=ccp(G_VisibleSizeWidth/2,300),delayTime=2.2,toStepId=64},
    -- 关闭对话框
    {stepId=64,clickRect=CCRectMake(G_VisibleSizeWidth-145,G_VisibleSizeHeight-92,152,97),hasCloseBtn=true,hasPanel=true,panlePos=ccp(10,G_VisibleSizeHeight-750),clickToNext=false,arrowDirect=2,arrowPos=ccp(G_VisibleSizeWidth-75,G_VisibleSizeHeight-220),toStepId=65},
    -- NPC对话
    {stepId=65,clickRect=nil,hasCloseBtn=true,hasPanel=true,panlePos=ccp(10,G_VisibleSizeHeight-750),clickToNext=true,arrowDirect=3,arrowPos=ccp(425,G_VisibleSizeHeight-161),toStepId=66},
    -- NPC对话
    {stepId=66,clickRect=nil,hasCloseBtn=true,hasPanel=true,panlePos=ccp(10,G_VisibleSizeHeight-750),clickToNext=true,arrowDirect=2,arrowPos=ccp(560,G_VisibleSizeHeight-260),toStepId=nil},
    {stepId=67,},--预留
    {stepId=68,},--预留
    {stepId=69,},--预留
    {stepId=70,},--预留

    -- 超级装备大师引导
    -- 点击进入大师详情界面
    {stepId=71,clickRect=CCRectMake(G_VisibleSizeWidth-202,G_VisibleSizeHeight-222,180,95),hasCloseBtn=true,hasPanel=true,panlePos=ccp(10,G_VisibleSizeHeight-850),clickToNext=false,arrowDirect=2,arrowPos=ccp(G_VisibleSizeWidth - 100,G_VisibleSizeHeight-350),delayTime=0.2,toStepId=72,event="guid.superequip.master"},
    -- NPC对话
    {stepId=72,clickRect=nil,hasCloseBtn=true,hasPanel=true,panlePos=ccp(10,G_VisibleSizeHeight-G_is5x(900,850)),clickToNext=true,arrowDirect=3,arrowPos=ccp(425,G_VisibleSizeHeight<1136 and (G_VisibleSizeHeight-161) or 975),toStepId=73},
    -- NPC对话
    {stepId=73,clickRect=nil,hasCloseBtn=true,hasPanel=true,panlePos=ccp(10,G_VisibleSizeHeight-G_is5x(900,850)),clickToNext=true,arrowDirect=3,arrowPos=ccp(425,G_VisibleSizeHeight-161),toStepId=74},
    -- 点击训练按钮
    {stepId=74,clickRect=CCRectMake(G_SW/4+20 - 90,G_SH-80-G_is5x(350, 300)-80-35,180,90),hasCloseBtn=true,hasPanel=true,panlePos=ccp(10,G_VisibleSizeHeight-G_is5x(900,850)),clickToNext=false,arrowDirect=1,arrowPos=ccp(G_VisibleSizeWidth/2,190),toStepId=75},
    -- NPC对话
    {stepId=75,clickRect=nil,hasCloseBtn=true,hasPanel=true,panlePos=ccp(10,G_VisibleSizeHeight-G_is5x(900,850)),clickToNext=true,arrowDirect=2,arrowPos=ccp(560,G_VisibleSizeHeight-260),toStepId=76},
    {stepId=76,clickRect=nil,hasCloseBtn=true,hasPanel=true,panlePos=ccp(10,G_VisibleSizeHeight-G_is5x(900,850)),clickToNext=true,arrowDirect=2,arrowPos=ccp(560,G_VisibleSizeHeight-260),toStepId=nil},
    {stepId=77,},--预留
    {stepId=78,},--预留
    {stepId=79,},--预留

    -- 超时空补给舰
    -- 点击补给舰按钮
    {stepId=80,clickRect=CCRectMake(G_VisibleSizeWidth-195,G_VisibleSizeHeight-240,175,90),hasCloseBtn=true,hasPanel=true,panlePos=ccp(10,G_VisibleSizeHeight-850),clickToNext=false,arrowDirect=2,arrowPos=ccp(G_VisibleSizeWidth-105,G_VisibleSizeHeight-365),delayTime=0.2,toStepId=81,event="guid.tender.start"},
    -- 点击升级按钮
    {stepId=81,clickRect=CCRectMake(G_VisibleSizeWidth/2-75,G_VisibleSizeHeight-465,148,70),hasCloseBtn=true,hasPanel=true,panlePos=ccp(10,G_VisibleSizeHeight-800),clickToNext=true,arrowDirect=2,arrowPos=ccp(G_VisibleSizeWidth/2,G_VisibleSizeHeight-585),toStepId=82},
    -- 点击悬赏任务页签
    {stepId=82,clickRect=CCRectMake(G_VisibleSizeWidth/2-10,G_VisibleSizeHeight-180,G_VisibleSizeWidth/2,93),hasCloseBtn=true,hasPanel=true,panlePos=ccp(10,G_VisibleSizeHeight-750),clickToNext=true,arrowDirect=2,arrowPos=ccp(G_VisibleSizeWidth*3/4,G_VisibleSizeHeight-275),toStepId=83},
    -- NPC对话
    {stepId=83,clickRect=nil,hasCloseBtn=true,hasPanel=true,panlePos=ccp(10,G_VisibleSizeHeight-750),clickToNext=true,arrowDirect=3,arrowPos=ccp(425,G_VisibleSizeHeight<1136 and (G_VisibleSizeHeight-161) or 975),toStepId=84},
    -- 关闭对话框
    {stepId=84,clickRect=CCRectMake(G_VisibleSizeWidth-145,G_VisibleSizeHeight-92,152,97),hasCloseBtn=true,hasPanel=true,panlePos=ccp(10,G_VisibleSizeHeight-750),clickToNext=false,arrowDirect=2,arrowPos=ccp(G_VisibleSizeWidth-75,G_VisibleSizeHeight-220),toStepId=85},
    -- 点击补给品
    {stepId=85,clickRect=CCRectMake(G_VisibleSizeWidth-195,G_VisibleSizeHeight-400,175,90),hasCloseBtn=true,hasPanel=true,panlePos=ccp(10,G_VisibleSizeHeight-850),clickToNext=false,arrowDirect=2,arrowPos=ccp(G_VisibleSizeWidth-105,G_VisibleSizeHeight-525),toStepId=86},
    -- NPC对话
    {stepId=86,clickRect=nil,hasCloseBtn=true,hasPanel=true,panlePos=ccp(10,G_VisibleSizeHeight-750),clickToNext=true,arrowDirect=3,arrowPos=ccp(425,G_VisibleSizeHeight<1136 and (G_VisibleSizeHeight-161) or 975),toStepId=87},
    -- 点击悬赏任务页签
    {stepId=87,clickRect=CCRectMake(G_VisibleSizeWidth/2-110,G_VisibleSizeHeight-180,220,98),hasCloseBtn=true,hasPanel=true,panlePos=ccp(10,G_VisibleSizeHeight-750),clickToNext=true,arrowDirect=2,arrowPos=ccp(G_VisibleSizeWidth/2,G_VisibleSizeHeight-275),toStepId=88},
    -- NPC对话
    {stepId=88,clickRect=nil,hasCloseBtn=true,hasPanel=true,panlePos=ccp(10,G_VisibleSizeHeight-750),clickToNext=true,arrowDirect=3,arrowPos=ccp(425,G_VisibleSizeHeight<1136 and (G_VisibleSizeHeight-161) or 975),toStepId=nil},
    {stepId=89,},--预留
    {stepId=90,},--预留
    {stepId=91,},--预留
    {stepId=92,},--预留
    {stepId=93,},--预留
    {stepId=94,},--预留
    {stepId=95,},--预留
    -- 指挥官徽章
    -- 点击玩家头像区域
    {stepId=96,clickRect=CCRectMake(-3,G_VisibleSizeHeight-170,130,175),hasCloseBtn=true,hasPanel=true,panlePos=ccp(10,G_VisibleSizeHeight-800),clickToNext=false,arrowDirect=2,arrowPos=ccp(65,G_VisibleSizeHeight-300),delayTime=0.2,toStepId=97,event="guid.medal"},
    -- 点击指挥官徽章按钮
    {stepId=97,clickRect=CCRectMake(21,G_VisibleSizeHeight-550,300,175),hasCloseBtn=true,hasPanel=true,panlePos=ccp(10,G_VisibleSizeHeight-900),clickToNext=false,arrowDirect=2,showGirl = false,arrowPos=ccp(171,G_VisibleSizeHeight-685),toStepId=98},
    -- NPC对话
    {stepId=98,clickRect=nil,hasCloseBtn=true,hasPanel=true,panlePos=ccp(10,G_VisibleSizeHeight-750),clickToNext=true,arrowDirect=3,arrowPos=ccp(425,G_VisibleSizeHeight<1136 and (G_VisibleSizeHeight-161) or 975),toStepId=nil},
    {stepId=99,},--预留
    {stepId=100,},--预留

    -- 异星战略
    {stepId=101,clickRect=CCRectMake(G_VisibleSizeWidth-208,147,150,75),hasCloseBtn=true,hasPanel=true,panlePos=ccp(10,G_VisibleSizeHeight/2-115),clickToNext=false,arrowDirect=1,arrowPos=ccp(G_VisibleSizeWidth-133,320),delayTime=0.2,toStepId=102,event="guid.alienArms.start"},
    {stepId=102,clickRect=nil,hasCloseBtn=true,hasPanel=true,panlePos=ccp(10,G_VisibleSizeHeight-750),clickToNext=true,arrowDirect=3,arrowPos=ccp(425,G_VisibleSizeHeight<1136 and (G_VisibleSizeHeight-161) or 975),toStepId=103},
    {stepId=103,clickRect=nil,hasCloseBtn=true,hasPanel=true,panlePos=ccp(10,G_VisibleSizeHeight-750),clickToNext=true,arrowDirect=3,arrowPos=ccp(425,G_VisibleSizeHeight<1136 and (G_VisibleSizeHeight-161) or 975),toStepId=nil},
    {stepId=104,},
    {stepId=105,},--预留
    {stepId=106,},--预留
    --战机过载
    --点击进入
    {stepId=107,clickRect=CCRectMake(G_VisibleSizeWidth-201,G_VisibleSizeHeight-540,179,89),hasCloseBtn=true,hasPanel=true,panlePos=ccp(10,G_VisibleSizeHeight-940),clickToNext=false,arrowDirect=2,arrowPos=ccp(G_VisibleSizeWidth-110,G_VisibleSizeHeight-650),delayTime=0.2,toStepId=108,event="guid.planeOl.control"},
     -- 点击抽奖按钮
    {stepId=108,clickRect=CCRectMake(G_VisibleSizeWidth/2+30,G_VisibleSizeHeight-458,180,68),hasCloseBtn=true,hasPanel=true,panlePos=ccp(10,G_VisibleSizeHeight-940),clickToNext=false,arrowDirect=2,arrowPos=ccp(G_VisibleSizeWidth/2+120,G_VisibleSizeHeight-560),toStepId=109},
    -- 点击免费抽奖按钮
    {stepId=109,clickRect=CCRectMake(G_VisibleSizeWidth/2+38,(G_VisibleSizeHeight-85-400*G_is5x(1.6,1.3)+75)/2,220,78),hasCloseBtn=true,hasPanel=true,panlePos=ccp(10,415),clickToNext=false,arrowDirect=1,arrowPos=ccp(G_VisibleSizeWidth/2+145,340),toStepId=110},
    --等待抽奖动画播放
    {stepId=110,clickRect=CCRectMake(G_VisibleSizeWidth/2-60,G_VisibleSizeHeight/2-60,120,120),hasCloseBtn=true,hasPanel=false,panlePos=ccp(-999,0),clickToNext=false,arrowDirect=1,arrowPos=ccp(-999,0),delayTime=0.6,showGirl=false,toStepId=111},
    -- 关闭抽奖面板
    {stepId=111,clickRect=CCRectMake(G_VisibleSizeWidth-137,G_VisibleSizeHeight-92,152,97),hasCloseBtn=true,hasPanel=true,panlePos=ccp(10,G_VisibleSizeHeight-750),clickToNext=false,arrowDirect=2,arrowPos=ccp(G_VisibleSizeWidth-75,G_VisibleSizeHeight-220),toStepId=112},
    -- 点击第一个槽位
    {stepId=112,clickRect=CCRectMake(15,G_VisibleSizeHeight-179,90,90),hasCloseBtn=true,hasPanel=true,panlePos=ccp(10,G_VisibleSizeHeight-700),clickToNext=false,arrowDirect=4,arrowPos=ccp(200,G_VisibleSizeHeight-134),toStepId=113},
    -- 选择零件
    {stepId=113,clickRect=CCRectMake(43,G_VisibleSizeHeight-660,120,120),hasCloseBtn=true,hasPanel=true,panlePos=ccp(10,G_VisibleSizeHeight-900),clickToNext=false,arrowDirect=4,arrowPos=ccp(300,G_VisibleSizeHeight-600),showGirl=false,toStepId=114},
    -- 展示零件加成信息
    {stepId=114,clickRect=CCRectMake(50,G_VisibleSizeHeight/2-200,540,300),hasCloseBtn=true,hasPanel=true,panlePos=ccp(10,20),clickToNext=true,arrowDirect=1,arrowPos=ccp(425,G_VisibleSizeHeight/2+200),showGirl=false,toStepId=115},
    -- 展示零件分解信息
    {stepId=115,clickRect=CCRectMake(45,G_VisibleSizeHeight/2-330,166,80),hasCloseBtn=true,hasPanel=true,panlePos=ccp(10,20),clickToNext=false,arrowDirect=1,arrowPos=ccp(G_VisibleSizeWidth/2-200,G_VisibleSizeHeight/2-110),showGirl=false,toStepId=116},
    --点击装配
    {stepId=116,clickRect=CCRectMake(G_VisibleSizeWidth/2+108,G_VisibleSizeHeight/2-330,166,80),hasCloseBtn=true,hasPanel=true,panlePos=ccp(10,20),clickToNext=false,arrowDirect=1,arrowPos=ccp(G_VisibleSizeWidth/2+180,G_VisibleSizeHeight/2-110),showGirl=false,toStepId=nil},
    --点击进入过载装置
    {stepId=117,clickRect=CCRectMake(G_VisibleSizeWidth-201,G_VisibleSizeHeight-700,179,89),hasCloseBtn=true,hasPanel=true,panlePos=ccp(10,G_VisibleSizeHeight-940),clickToNext=false,arrowDirect=1,arrowPos=ccp(G_VisibleSizeWidth-110,G_VisibleSizeHeight-530),delayTime=0.2,toStepId=118,event="guid.planeOl.device"},
    --npc
    {stepId=118,clickRect=nil,hasCloseBtn=true,hasPanel=true,panlePos=ccp(10,G_VisibleSizeHeight-750),clickToNext=true,arrowDirect=3,arrowPos=ccp(425,G_VisibleSizeHeight-161),toStepId=nil},
    {stepId=119,},--预留
    {stepId=120,},--预留
    -- 配件反应堆
    {stepId=121,clickRect=CCRectMake(22,G_VisibleSizeHeight-250-675,600,340),hasCloseBtn=true,hasPanel=true,panlePos=ccp(10,G_VisibleSizeHeight-450),clickToNext=false,arrowDirect=1,arrowPos=ccp(G_VisibleSizeWidth/2,G_VisibleSizeHeight - 500),delayTime=0.05,toStepId=122,event="guid.reactor.start"},
    {stepId=122,clickRect=nil,hasCloseBtn=true,hasPanel=true,panlePos=ccp(10,G_VisibleSizeHeight-830),clickToNext=true,arrowDirect=2,arrowPos=ccp(G_VisibleSizeWidth/2,G_VisibleSizeHeight-600),toStepId=123},
    {stepId=123,clickRect=nil,hasCloseBtn=true,hasPanel=true,panlePos=ccp(10,G_VisibleSizeHeight-400),clickToNext=true,arrowDirect=3,arrowPos=ccp(425,500),toStepId=nil},
    {stepId=124,},--预留
    {stepId=125,},--预留

    -- 飞艇
    -- 进入系统主UI，对系统进行文本简介
    {stepId=126,clickRect=nil,hasCloseBtn=true,hasPanel=true,panlePos=ccp(10,G_VisibleSizeHeight-830),clickToNext=true,arrowDirect=2,arrowPos=ccp(G_VisibleSizeWidth/2,G_VisibleSizeHeight-600),toStepId=127,event="guid.warship.start"},
    -- 点击升级按钮
    {stepId=127,clickRect=CCRectMake(5,5,160,160),hasCloseBtn=true,hasPanel=false,panlePos=ccp(10,G_VisibleSizeHeight-830),clickToNext=false,arrowDirect=1,arrowPos=ccp(86, 280),toStepId=128},
    -- 点击建筑升级按钮
    {stepId=128,clickRect=CCRectMake(G_SW*0.5-140,5,280,100),hasCloseBtn=true,hasPanel=true,panlePos=ccp(10,G_VisibleSizeHeight-830),clickToNext=false,arrowDirect=1,arrowPos=ccp(G_SW*0.5, 200),toStepId=129},
    -- 点击右上角关闭
    {stepId=129,clickRect=CCRectMake(G_SW-180,G_SH-90,210,90),hasCloseBtn=true,hasPanel=false,panlePos=ccp(10,G_VisibleSizeHeight-830),clickToNext=true,arrowDirect=2,arrowPos=ccp(G_SW-60,G_SH-260),toStepId=130},
    -- 点击强化 -- 点击科技
    {stepId=130,clickRect=CCRectMake(160,5,160,160),hasCloseBtn=true,hasPanel=true,panlePos=ccp(10,G_VisibleSizeHeight-830),clickToNext=false,arrowDirect=1,arrowPos=ccp(246, 280),toStepId=131},
    -- 点击中间的全体血量I的科技，点科技按钮
    {stepId=131,clickRect=CCRectMake(260,G_SH-306,120,120),hasCloseBtn=true,hasPanel=true,panlePos=ccp(10,G_SH-600),clickToNext=false,arrowDirect=2,arrowPos=ccp(320, 660),toStepId=132},
    -- 点击升级
    {stepId=132,clickRect=CCRectMake(240,(G_SH-580)*0.5+10,160,80),hasCloseBtn=true,hasPanel=false,panlePos=ccp(10,100),clickToNext=false,arrowDirect=2,arrowPos=ccp(320, 300),toStepId=133},
    -- 点击小窗口右上角关闭
    {stepId=133,clickRect=CCRectMake(525,G_SH-(G_SH-580)*0.5-50,60,60),hasCloseBtn=true,hasPanel=false,panlePos=ccp(10,200),clickToNext=false,arrowDirect=2,arrowPos=ccp(520, 400),toStepId=134},
    -- 点组装按钮
    {stepId=134,clickRect=CCRectMake(388,G_SH-168-15,180,50+30),hasCloseBtn=true,hasPanel=true,panlePos=ccp(10,300),clickToNext=false,arrowDirect=2,arrowPos=ccp(490, G_SH-300),toStepId=135},
    -- 点击装配。
    {stepId=135,clickRect=CCRectMake(35,215,130,130),hasCloseBtn=true,hasPanel=false,panlePos=ccp(10,600),clickToNext=false,arrowDirect=1,arrowPos=ccp(100, 500),toStepId=136},
    {stepId=136,clickRect=CCRectMake(100,(G_SH-660)*0.5+10,166,80),hasCloseBtn=false,hasPanel=false,panlePos=ccp(10,600),clickToNext=false,arrowDirect=1,arrowPos=ccp(130, 500), toStepId=137},
    {stepId=137,clickRect=nil,hasCloseBtn=true,hasPanel=true,panlePos=ccp(10,G_VisibleSizeHeight-830),clickToNext=true,arrowDirect=2,arrowPos=ccp(G_VisibleSizeWidth/2,G_VisibleSizeHeight-600),toStepId=nil},
    {stepId=138,},--预留
    {stepId=139,},--预留
    {stepId=140,},--预留

    -- 补给舰科技
    -- 点击补给舰科技按钮
    {stepId=141,clickRect=CCRectMake(G_VisibleSizeWidth-195,G_VisibleSizeHeight-875,175,82),hasCloseBtn=true,hasPanel=true,panlePos=ccp(10,G_VisibleSizeHeight-600),clickToNext=false,arrowDirect=1,arrowPos=ccp(G_VisibleSizeWidth-105,G_VisibleSizeHeight-680),delayTime=0.2,toStepId=142,event="guid.tenderTech.start"},
    -- NPC对话
    {stepId=142,clickRect=nil,hasCloseBtn=true,hasPanel=true,panlePos=ccp(10,G_VisibleSizeHeight-800),clickToNext=true,arrowDirect=2,arrowPos=ccp(G_VisibleSizeWidth/2,G_VisibleSizeHeight-585),toStepId=143},
    -- 点击合成页签
    {stepId=143,clickRect=CCRectMake(G_VisibleSizeWidth/2-2,G_VisibleSizeHeight-150,G_VisibleSizeWidth/2,75),hasCloseBtn=true,hasPanel=true,panlePos=ccp(10,G_VisibleSizeHeight-750),clickToNext=false,arrowDirect=2,arrowPos=ccp(G_VisibleSizeWidth*3/4,G_VisibleSizeHeight-275),toStepId=144},
    -- NPC对话
    {stepId=144,clickRect=nil,hasCloseBtn=true,hasPanel=true,panlePos=ccp(10,G_VisibleSizeHeight-750),clickToNext=true,arrowDirect=3,arrowPos=ccp(425, 975),toStepId=145},
    -- 点击第二个icon
    {stepId=145,clickRect=CCRectMake(G_VisibleSizeWidth/2-115,G_VisibleSizeHeight-700,110,120),hasCloseBtn=true,hasPanel=true,panlePos=ccp(10,G_VisibleSizeHeight-960),clickToNext=false,arrowDirect=2,arrowPos=ccp(G_VisibleSizeWidth/2-60,G_VisibleSizeHeight-800),toStepId=146},
    -- 点击合成
    {stepId=146,clickRect=CCRectMake(G_VisibleSizeWidth/2-85,G_VisibleSizeHeight-578,170,70),hasCloseBtn=true,hasPanel=true,panlePos=ccp(10,G_VisibleSizeHeight-960),clickToNext=false,arrowDirect=2,arrowPos=ccp(G_VisibleSizeWidth/2,G_VisibleSizeHeight-700),toStepId=nil},
    {stepId=147,},--预留
    {stepId=148,},--预留
    {stepId=149,},--预留

    -- 超级装备抽奖引导 从superEquipGuideMgr复制过来
    {stepId=150,clickRect=CCRectMake(167,30,150,80),hasCloseBtn=true,hasPanel=true,panlePos=ccp(10,300),clickToNext=false,arrowDirect=1,arrowPos=ccp(240,200),showGirl=true,delayTime=0.2,toStepId=151,event="guid.superEquip.start"},
    {stepId=151,clickRect=CCRectMake(365,G_VisibleSizeHeight-780,220,70),hasCloseBtn=true,hasPanel=true,panlePos=ccp(10,0),showGirl=true,delayTime=0.2,toStepId=nil},
    {stepId=152,},--预留
    {stepId=153,},--预留
    {stepId=154,},--预留

    -- 协同指挥引导
    -- 点协同指挥入口
    {stepId=155,clickRect=CCRectMake(G_SW/2-100,G_SH-350,200,200),hasCloseBtn=true,hasPanel=true,panlePos=ccp(10,G_SH-800),clickToNext=false,arrowDirect=3,arrowPos=ccp(135,G_SH-450),delayTime=0.2,toStepId=156,event="guid.coordination.start"},
    -- NPC
    {stepId=156,clickRect=nil,hasCloseBtn=true,hasPanel=true,panlePos=ccp(10,G_VisibleSizeHeight-800),clickToNext=true,arrowDirect=2,arrowPos=ccp(G_VisibleSizeWidth/2,G_VisibleSizeHeight-585),toStepId=157},
    -- 点部队1
    {stepId=157,clickRect=CCRectMake(G_SW-147,G_SH-228,140,150),hasCloseBtn=true,hasPanel=true,panlePos=ccp(10,G_SH-750),clickToNext=false,arrowDirect=3,arrowPos=ccp(270,G_SH-400),toStepId=158},
    -- NPC
    {stepId=158,clickRect=nil,hasCloseBtn=true,hasPanel=true,panlePos=ccp(10,G_VisibleSizeHeight-750),clickToNext=true,arrowDirect=3,arrowPos=ccp(425, 975),toStepId=nil},
    {stepId=159,},--预留
    {stepId=160,},--预留

    -- 战争传记引导
    {stepId=161,clickRect=CCRectMake(G_SW-100,G_SH-807,180,90),hasCloseBtn=true,hasPanel=true,panlePos=ccp(10,G_VisibleSizeHeight-700),clickToNext=false,arrowDirect=2,arrowPos=ccp(G_VisibleSizeWidth - 105,G_VisibleSizeHeight-360),delayTime=0.2,toStepId=162,event="guid.warTale.start"},--点关卡按钮
	{stepId=162,clickRect=CCRectMake(G_SW-150,190,180,90),hasCloseBtn=true,hasPanel=true,panlePos=ccp(10,G_VisibleSizeHeight-500),clickToNext=false,arrowDirect=2,arrowPos=ccp(G_VisibleSizeWidth - 105,G_VisibleSizeHeight-360),delayTime=0.2,toStepId=163},--点研究入口
	{stepId=163,clickRect=CCRectMake(393,G_SH-655,100,100),hasCloseBtn=true,hasPanel=true,panlePos=ccp(10,100),clickToNext=false,arrowDirect=2,arrowPos=ccp(G_VisibleSizeWidth/2,G_VisibleSizeHeight-585),delayTime=0.2,toStepId=164},--点研究按钮
	{stepId=164,clickRect=CCRectMake(520,G_SH-95,124,100),hasCloseBtn=true,hasPanel=false,panlePos=ccp(10,100),delayTime=0.2,clickToNext=false,arrowDirect=2,arrowPos=ccp(135,G_SH-450),toStepId=165},--点关闭研究窗口按钮
	{stepId=165,clickRect=CCRectMake(520,G_SH-95,124,100),hasCloseBtn=true,hasPanel=false,panlePos=ccp(10,100),delayTime=0.2,clickToNext=false,arrowDirect=2,arrowPos=ccp(135,G_SH-450),toStepId=166},--点关闭关卡按钮
	{stepId=166,clickRect=CCRectMake(0,G_SH-195,124,100),hasCloseBtn=true,hasPanel=true,panlePos=ccp(10,100),delayTime=0.2,clickToNext=false,arrowDirect=2,arrowPos=ccp(135,G_SH-450),toStepId=167},--点领地按钮
	{stepId=167,clickRect=CCRectMake(G_SW/2-62,G_SH/2+320,124,100),hasCloseBtn=true,hasPanel=true,panlePos=ccp(10,100),delayTime=0.2,clickToNext=false,arrowDirect=3,arrowPos=ccp(135,G_SH-450),toStepId=168},--点奖励
	{stepId=168,clickRect=CCRectMake(G_SW/2+180,G_SH/2+315,124,100),hasCloseBtn=true,hasPanel=true,panlePos=ccp(10,100),delayTime=0.2,clickToNext=false,arrowDirect=3,arrowPos=ccp(135,G_SH-450),toStepId=169},--关闭奖励窗口
	{stepId=169,clickRect=CCRectMake(0,G_SH-195,124,100),hasCloseBtn=true,hasPanel=false,panlePos=ccp(10,100),delayTime=0.2,clickToNext=false,arrowDirect=3,arrowPos=ccp(135,G_SH-450),toStepId=170},--点领地按钮
	{stepId=170,clickRect=CCRectMake(G_SW/2+115,G_SH/2+200,124,100),hasCloseBtn=true,hasPanel=true,panlePos=ccp(10,100),delayTime=0.2,clickToNext=false,arrowDirect=3,arrowPos=ccp(135,G_SH-450),toStepId=171},--点激活
	{stepId=171,clickRect=CCRectMake(G_SW/2-220,G_SH/2 - 220,160,160),hasCloseBtn=true,hasPanel=false,arrowDirect=3,arrowPos=ccp(135,G_SH-450),panlePos=ccp(10,600),delayTime=0.2,clickToNext=false,toStepId=nil},--确认激活
    {stepId=172,},--预留
    {stepId=173,},--预留
    {stepId=174,},--预留
    {stepId=175,},--预留

    -- 灭世机甲引导
    -- npc对话
    {stepId=176,clickRect=nil,hasCloseBtn=true,hasPanel=true,panlePos=ccp(10,G_VisibleSizeHeight/2-300),clickToNext=true,arrowDirect=nil,arrowPos=nil,delayTime=0.2,toStepId=177,event="guid.mecha.start"},
    -- 对话
    {stepId=177,clickRect=nil,hasCloseBtn=false,hasPanel=false,panlePos=nil,clickToNext=false,arrowDirect=nil,arrowPos=nil,delayTime=0.2,toStepId=178},
    -- 点建筑
    {stepId=178,clickRect=CCRectMake(220,G_SH-605,100,100),hasCloseBtn=true,hasPanel=true,panlePos=ccp(10,100),clickToNext=false,arrowDirect=1,arrowPos=ccp(150+120,G_VisibleSizeHeight-400),delayTime=0.2,toStepId=179},
    -- 对话
    {stepId=179,clickRect=nil,hasCloseBtn=true,hasPanel=true,panlePos=ccp(10,G_VisibleSizeHeight/2-300),clickToNext=true,arrowDirect=nil,arrowPos=nil,delayTime=0.2,toStepId=180},
    -- 点机甲，进入组装界面
    {stepId=180,clickRect=CCRectMake(G_SW/2-62,G_SH/2+15,150,150),hasCloseBtn=true,hasPanel=true,panlePos=ccp(10,G_VisibleSizeHeight/2-300),clickToNext=false,arrowDirect=2,arrowPos=ccp(G_SW/2,G_SH/2-220),delayTime=0.2,toStepId=181},
    -- 点机甲头部
    {stepId=181,clickRect=CCRectMake(G_SW/2-36,G_SH-412,100,100),hasCloseBtn=true,hasPanel=false,panlePos=nil,clickToNext=false,arrowDirect=2,arrowPos=ccp(G_SW/2+20,G_SH-520),delayTime=0.2,toStepId=182},
    -- 点组装按钮
    {stepId=182,clickRect=CCRectMake(G_SW/2-70,-5,140,70),hasCloseBtn=true,hasPanel=true,panlePos=ccp(10,250),clickToNext=false,arrowDirect=1,arrowPos=ccp(G_SW/2,130),delayTime=0.2,girlPos=2,toStepId=183},
    -- 点关闭
    {stepId=183,clickRect=CCRectMake(G_SW-115,G_SH-85,115,85),hasCloseBtn=true,hasPanel=false,panlePos=nil,clickToNext=false,arrowDirect=2,arrowPos=ccp(G_SW-70,G_SH-220),delayTime=0.2,toStepId=184},
    -- 点按钮，进入机甲强化
    {stepId=184,clickRect=CCRectMake(G_SW-130,G_SH/2-128,130,100),hasCloseBtn=true,hasPanel=true,panlePos=ccp(10,100),clickToNext=false,arrowDirect=2,arrowPos=ccp(G_SW-65,G_SH/2-250),delayTime=0.2,toStepId=185},
    -- 点强化按钮
    {stepId=185,clickRect=CCRectMake(G_SW/2-105,5,210,60),hasCloseBtn=true,hasPanel=true,panlePos=ccp(10,300),clickToNext=false,arrowDirect=1,arrowPos=ccp(G_SW/2,150),delayTime=0.2,toStepId=186},
    -- 对话
    {stepId=186,clickRect=nil,hasCloseBtn=true,hasPanel=true,panlePos=ccp(10,G_VisibleSizeHeight-800),clickToNext=true,arrowDirect=nil,arrowPos=nil,delayTime=0.2,toStepId=nil},
    {stepId=187,},--预留
    {stepId=188,},--预留
    {stepId=189,},--预留
    {stepId=190,},--预留
    {stepId=191,},--预留
    {stepId=192,},--预留
    {stepId=193,},--预留
    {stepId=194,},--预留
    {stepId=195,},--预留
    {stepId=196,},--预留
    {stepId=197,},--预留
    {stepId=198,},--预留
    {stepId=199,},--预留

    --对对碰活动引导
    {stepId=200,clickRect=nil,hasCloseBtn=false,hasPanel=true,panlePos=ccp(10,G_SH - 836),clickToNext=true,arrowDirect=1,showGirl=true,toStepId=201,delayTime = 0.2},
    {stepId=201,clickRect=CCRectMake(270,G_SH - 972,100,100),hasCloseBtn=false,hasPanel=true,panlePos=ccp(10,G_SH - 836),clickToNext=false,arrowDirect=1,showGirl=true,delayTime = 0.2},
    {stepId=202,clickRect=CCRectMake(169,G_SH - 863,100,100),hasCloseBtn=false,hasPanel=true,panlePos=ccp(10,G_SH - 766),clickToNext=true,arrowDirect=1,showGirl=true,delayTime = 0.2},
    {stepId=203,clickRect=CCRectMake(150,G_SH - 972,100,100),hasCloseBtn=false,hasPanel=true,panlePos=ccp(10,G_SH - 836),clickToNext=false,arrowDirect=1,showGirl=true,delayTime = 0.2},
    {stepId=204,clickRect=CCRectMake(378,G_SH - 593,100,100),hasCloseBtn=false,hasPanel=true,panlePos=ccp(10,G_SH - 836),clickToNext=false,arrowDirect=1,showGirl=true,delayTime = 0.2},
    --舰队编制 
    -- npc对话
    {stepId=205,clickRect=nil,hasCloseBtn=true,hasPanel=true,panlePos=ccp(10,G_VisibleSizeHeight/2-300),clickToNext=true,arrowDirect=nil,arrowPos=nil,delayTime=0.2,toStepId=206,event="guid.shipformation.start"},
    -- 点建筑 0 -334
    {stepId=206,clickRect=CCRectMake(50,G_SH-(G_iphoneType_X and 860 or(G_isIPad(1, 2)  == 1 and 590 or 750)),100,100),hasCloseBtn=true,hasPanel=true,panlePos=ccp(10,100),clickToNext=false,arrowDirect=1,girlPos = 2,arrowPos=ccp(150+120,G_VisibleSizeHeight-400),delayTime=0.2,toStepId=207},
    --点击编辑指挥部
    {stepId=207,clickRect=CCRectMake(G_SW / 2 - 50 ,G_SH - 250,100,100),hasCloseBtn=true,hasPanel=true,panlePos=ccp(10,100),clickToNext=false,arrowDirect=1,girlPos = 2,arrowPos=ccp(150+120,G_VisibleSizeHeight-400),delayTime=0.2,toStepId=208},
    --点击战列舰
    {stepId=208,clickRect=CCRectMake(95 - 50 ,G_SH - 480 -50,100,100),hasCloseBtn=true,hasPanel=true,panlePos=ccp(10,100),clickToNext=false,arrowDirect=1,girlPos = 2,arrowPos=ccp(150+120,G_VisibleSizeHeight-400),delayTime=0.2,toStepId=209},
    --对话
    {stepId=209,clickRect=nil,hasCloseBtn=true,hasPanel=true,panlePos=ccp(10,G_VisibleSizeHeight/2-300),clickToNext=true,arrowDirect=nil,arrowPos=nil,delayTime=0.2,toStepId=210},
    {stepId=210,clickRect=nil,hasCloseBtn=true,hasPanel=true,panlePos=ccp(10,G_VisibleSizeHeight/2-300),clickToNext=true,arrowDirect=nil,arrowPos=nil,delayTime=0.2,toStepId=211},
    {stepId=211,clickRect=nil,hasCloseBtn=true,hasPanel=true,panlePos=ccp(10,G_VisibleSizeHeight/2-300),clickToNext=true,arrowDirect=nil,arrowPos=nil,delayTime=0.2,toStepId=212},
     --点击关闭,退出到主界面
    {stepId=212,clickRect=CCRectMake(G_SW - 55 - 50,G_SH - 48 - 50,100,100),hasCloseBtn=true,hasPanel=true,panlePos=ccp(10,100),clickToNext=false,arrowDirect=1,girlPos = 2,arrowPos=ccp(150+120,G_VisibleSizeHeight-400),delayTime=0.2,toStepId=213},
    --介绍会议
    {stepId=213,clickRect=CCRectMake(140,G_SH - 435 - 50,100,100),hasCloseBtn=true,hasPanel=true,panlePos=ccp(10,100),clickToNext=true,arrowDirect=1,girlPos = 2,arrowPos=ccp(150+120,G_VisibleSizeHeight-400),delayTime=0.2,toStepId=214},
    --点击挖掘
    {stepId=214,clickRect=CCRectMake(G_SW- 200 - 50,G_SH - 435 - 50,100,100),hasCloseBtn=true,hasPanel=true,panlePos=ccp(10,100),clickToNext=false,arrowDirect=1,girlPos = 2,arrowPos=ccp(150+120,G_VisibleSizeHeight-400),delayTime=0.2,toStepId=215},
     --介绍商店
    {stepId=215,clickRect=CCRectMake(0,G_SH - 300,100,100),hasCloseBtn=true,hasPanel=true,panlePos=ccp(10,100),clickToNext=true,arrowDirect=1,girlPos = 2,arrowPos=ccp(150+120,G_VisibleSizeHeight-400),delayTime=0.2,toStepId=216},
    --介绍拼合
    {stepId=216,clickRect=CCRectMake(G_SW / 2 - 50,G_SH - 250 - 50,100,100),hasCloseBtn=true,hasPanel=true,panlePos=ccp(10,100),clickToNext=true,arrowDirect=1,girlPos = 2,arrowPos=ccp(150+120,G_VisibleSizeHeight-400),delayTime=0.2,toStepId=217},
     --对话
    {stepId=217,clickRect=nil,hasCloseBtn=true,hasPanel=true,panlePos=ccp(10,G_SH - 550),clickToNext=true,girlPos = 2,arrowDirect=nil,arrowPos=nil,delayTime=0.2,toStepId=218},
    {stepId=218,clickRect=CCRectMake(225,G_SH - 518,100,100),hasCloseBtn=true,hasPanel=true,panlePos=ccp(10,100),clickToNext=false,arrowDirect=1,girlPos = 2,arrowPos=ccp(150+120,G_VisibleSizeHeight-400),delayTime=0.2},--预留
    {stepId=219,},--预留
    {stepId=220,},--预留
    {stepId=221,},--预留
    {stepId=222,},--预留
    {stepId=223,},--预留

    --点击海神雕像建筑
    {stepId=224,clickRect=CCRectMake(G_SW - 180,G_SH-(G_iphoneType_X and 618 or(G_isIPad(1, 2)  == 1 and 348 or 508)),100,100),scale = 1,hasCloseBtn=true,hasPanel=true,panlePos=ccp(10,100),clickToNext=false,arrowDirect=1,girlPos = 2,arrowPos=ccp(150+120,G_VisibleSizeHeight-400),delayTime=0.2,toStepId=nil,event="guid.poseidon.start"},
    --点击王冠
    {stepId=225,clickRect=CCRectMake(377,G_SH - 215,100,100),hasCloseBtn=true,hasPanel=true,panlePos=ccp(10,100),clickToNext=false,scale = 1.5,arrowDirect=1,girlPos = 2,arrowPos=ccp(150+120,G_VisibleSizeHeight-400),delayTime=0.2,toStepId=nil},
    --点击强化
    {stepId=226,clickRect=CCRectMake(95 - 50 ,G_SH - 480 -50,100,100),hasCloseBtn=true,hasPanel=true,panlePos=ccp(10,500),scale = 3,clickToNext=false,arrowDirect=1,girlPos = 2,arrowPos=ccp(150+120,G_VisibleSizeHeight-400),delayTime=0.2,toStepId=227},
    --展示主动技能
    {stepId=227,clickRect=nil,hasCloseBtn=true,hasPanel=true,panlePos=ccp(10,500),clickToNext=true,arrowDirect=nil,arrowPos=nil,delayTime=0.3,toStepId=nil},
    {stepId=228,},--预留
    {stepId=229,},--预留
    {stepId=230,},--预留

    --点击深海秘宝建筑
    {stepId=231,clickRect=CCRectMake(G_SW - 180,G_SH-(G_iphoneType_X and 618 or(G_isIPad(1, 2)  == 1 and 348 or 508)),100,100),scale = 1,hasCloseBtn=true,hasPanel=true,panlePos=ccp(10,450),clickToNext=false,arrowDirect=2,girlPos = 2,arrowPos=ccp(250,150),delayTime=0.2,toStepId=nil,event="guid.relic.start"},
}