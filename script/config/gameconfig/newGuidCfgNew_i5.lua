
--stepId=步骤ID ,clickRect=可点击区域,hasCloseBtn=是否有关闭按钮,hasPanle=是否有面板,panlePos=面板坐标,clickToNext=点击屏幕进入下一步？ arrowDirect=1:向下 2:向上 3:右上    delayTime 可以不配置，显示引导面板的延迟时间 showGirl=是否显示小秘书 arrowPos = nil 时不显示箭头 showBlockBg 是否显示黑色背景遮盖(true 不显示clip，显示黑色背景 nil 显示clip 不显示黑色背景  false 不显示clip 不显示黑色迷雾效果 )
--portFocus -- 屏幕坐标

i5_space=90
newGuidCfg={
    --npc对话
    {stepId=1,clickRect=nil,hasCloseBtn=false,hasPanle=true,panlePos=ccp(10,400+i5_space),clickToNext=true,arrowDirect=1,arrowPos=nil,showGirl=true,toStepId=2},
    -- 等待点击第一关关卡
    {stepId=2,clickRect=CCRectMake(93,153,170,162),hasCloseBtn=false,hasPanle=true,panlePos=ccp(10,400+i5_space),clickToNext=false,arrowDirect=1,arrowPos=ccp(180,410),showGirl=false,toStepId=3},
    -- 第一关战斗
    {stepId=3,clickRect=nil,hasCloseBtn=false,hasPanle=false,panlePos=nil,clickToNext=false,arrowDirect=1,arrowPos=nil,toStepId=4},
    -- 第一关战斗结束面板
    {stepId=4,clickRect=CCRectMake(219,210+i5_space,200,100),hasCloseBtn=false,hasPanle=true,panlePos=ccp(10,580+i5_space),clickToNext=false,arrowDirect=1,arrowPos=ccp(320,430+i5_space),showBlockBg = false,showGirl=false,toStepId=5},
    -- 等待点击第二关关卡
    {stepId=5,clickRect=CCRectMake(235,275,170,160),hasCloseBtn=false,hasPanle=true,panlePos=ccp(10,540+i5_space),clickToNext=false,arrowDirect=1,arrowPos=ccp(320,540),showGirl=false,toStepId=6},
    -- 第二关战斗
    {stepId=6,clickRect=nil,hasCloseBtn=false,hasPanle=false,panlePos=nil,clickToNext=false,arrowDirect=1,arrowPos=nil,toStepId=7},
    -- 第二关战斗结束面板
    {stepId=7,clickRect=CCRectMake(219,210+i5_space,200,100),hasCloseBtn=false,hasPanle=true,panlePos=ccp(10,580+i5_space),clickToNext=false,arrowDirect=1,arrowPos=ccp(320,430+i5_space),showBlockBg = false,showGirl=false,toStepId=8},
    -- 命名面板
    {stepId=8,clickRect=nil,hasCloseBtn=false,hasPanle=false,panlePos=ccp(10,400+i5_space),clickToNext=false,arrowDirect=1,arrowPos=ccp(100,100),showBlockBg = false,toStepId=9},
    -- 等待点击角色信息区
    {stepId=9,clickRect=CCRectMake(-5,785+i5_space*2,130,175),hasCloseBtn=true,hasPanle=true,panlePos=ccp(10,450+i5_space*2),clickToNext=false,arrowDirect=6,arrowPos=ccp(195,685+i5_space*2),showGirl=false,toStepId=10},
    -- 等待点击升级“统率”
    {stepId=10,clickRect=CCRectMake(495,310+i5_space,130,130),hasCloseBtn=true,hasPanle=true,panlePos=ccp(10,600+i5_space),clickToNext=false,arrowDirect=1,arrowPos=ccp(560,545+i5_space),showGirl=false,toStepId=11},
    -- 等待点击“技能”页签
    {stepId=11,clickRect=CCRectMake(220,870+i5_space,200,110),hasCloseBtn=true,hasPanle=true,panlePos=ccp(10,480+i5_space),clickToNext=false,arrowDirect=2,arrowPos=ccp(325,765+i5_space),showGirl=false,toStepId=12},
    --等待点击升级“命中”
    {stepId=12,clickRect=CCRectMake(484,711+i5_space,130,130),hasCloseBtn=true,hasPanle=true,panlePos=ccp(10,450+i5_space),clickToNext=false,arrowDirect=2,arrowPos=ccp(550,615+i5_space),showGirl=false,toStepId=13},
    --等待关闭玩家信息面板
    {stepId=13,clickRect=CCRectMake(485,955+i5_space,165,100),hasCloseBtn=true,hasPanle=true,panlePos=ccp(10,600+i5_space),clickToNext=false,arrowDirect=3,arrowPos=ccp(415,865+i5_space),showGirl=false,toStepId=14},
    --等待点击“关卡”按钮
    {stepId=14,clickRect=CCRectMake(110,-13,130,130),hasCloseBtn=true,hasPanle=true,panlePos=ccp(10,350),clickToNext=false,arrowDirect=1,arrowPos=ccp(177,235),showGirl=false,toStepId=15},
    --等待点击第三关关卡
    {stepId=15,clickRect=CCRectMake(155,450,170,162),hasCloseBtn=true,hasPanle=true,panlePos=ccp(10,750+i5_space),clickToNext=false,arrowDirect=1,arrowPos=ccp(240,725),showGirl=false,toStepId=16},
    -- 第三关战斗
    {stepId=16,clickRect=nil,hasCloseBtn=false,hasPanle=false,panlePos=nil,clickToNext=false,arrowDirect=1,arrowPos=nil,toStepId=17},
    -- 第三关战斗结束面板
    {stepId=17,clickRect=CCRectMake(219,210+i5_space,200,100),hasCloseBtn=false,hasPanle=false,panlePos=ccp(10,550+i5_space),clickToNext=false,arrowDirect=1,arrowPos=ccp(320,430+i5_space),showBlockBg = false,toStepId=18},
    --等待点击第四关关卡
    {stepId=18,clickRect=CCRectMake(93,683,170,162),hasCloseBtn=true,hasPanle=true,panlePos=ccp(10,300+i5_space),clickToNext=false,arrowDirect=2,arrowPos=ccp(185,575),showGirl=false,toStepId=19},
    -- 第四关战斗
    {stepId=19,clickRect=nil,hasCloseBtn=false,hasPanle=false,panlePos=nil,clickToNext=false,arrowDirect=1,arrowPos=nil,toStepId=20},
    -- 第四关战斗结果
    {stepId=20,clickRect=CCRectMake(219,210+i5_space,200,100),hasCloseBtn=false,hasPanle=false,panlePos=ccp(10,550+i5_space),clickToNext=false,arrowDirect=1,arrowPos=ccp(320,430+i5_space),showBlockBg = false,toStepId=21},
    -- 点击资源位，铁矿
    {stepId=21,clickRect=CCRectMake(293,485+i5_space,150,130),hasCloseBtn=true,hasPanle=true,panlePos=ccp(10,150+i5_space),clickToNext=false,arrowDirect=2,arrowPos=ccp(370,365+i5_space),portFocus=ccp(-697,-470),toStepId=22},
    -- 选择铁矿厂
    {stepId=22,clickRect=CCRectMake(20,650+80+i5_space,600,170),hasCloseBtn=true,hasPanle=true,panlePos=ccp(10,200+i5_space),clickToNext=false,arrowDirect=2,arrowPos=ccp(330,580+i5_space),toStepId=23},
    --等待点击”建造“
    {stepId=23,clickRect=CCRectMake(398,131+i5_space,200,140),hasCloseBtn=true,hasPanle=true,panlePos=ccp(10,400+i5_space),clickToNext=false,arrowDirect=1,arrowPos=ccp(500,365+i5_space),toStepId=24},
    --等待点击指挥中心建筑图标
    {stepId=24,clickRect=CCRectMake(200,750,200,200),hasCloseBtn=true,hasPanle=true,panlePos=ccp(10,380),clickToNext=false,arrowDirect=2,arrowPos=ccp(295,605),showGirl=false,portFocus=ccp(0,-470),toStepId=25},
    -- 等待点击“升级”按钮
    {stepId=25,clickRect=CCRectMake(395,125+i5_space,200,140),hasCloseBtn=true,hasPanle=true,panlePos=ccp(10,450+i5_space),clickToNext=false,arrowDirect=1,arrowPos=ccp(500,350+i5_space),toStepId=26},
    -- 等待关闭指挥中心面板 
    {stepId=26,clickRect=CCRectMake(485,955+i5_space,165,100),hasCloseBtn=true,hasPanle=true,panlePos=ccp(10,600+i5_space),clickToNext=false,arrowDirect=3,arrowPos=ccp(405,865+i5_space),showGirl=false,toStepId=27},
    --等待点击造船厂
    {stepId=27,clickRect=CCRectMake(362,390,200,150),hasCloseBtn=true,hasPanle=true,panlePos=ccp(10,720),clickToNext=false,arrowDirect=1,arrowPos=ccp(460,650),showGirl=false,portFocus=ccp(-245,-470),toStepId=28},
    -- 等待点击“生产”页签
    {stepId=28,clickRect=CCRectMake(208,860+i5_space,222,125),hasCloseBtn=true,hasPanle=true,panlePos=ccp(10,280+i5_space),clickToNext=false,arrowDirect=2,arrowPos=ccp(320,720+i5_space),showGirl=false,toStepId=29},
    --选择轻型战列舰
    {stepId=29,clickRect=CCRectMake(20,730+i5_space,600,150),hasCloseBtn=true,hasPanle=true,panlePos=ccp(10,420+i5_space),clickToNext=false,arrowDirect=2,arrowPos=ccp(320,620+i5_space),showGirl=false,toStepId=30},
    -- 等待点击生产按钮
    {stepId=30,clickRect=CCRectMake(386,-59+i5_space,207,100),hasCloseBtn=true,hasPanle=true,panlePos=ccp(10,400+i5_space),clickToNext=false,arrowDirect=1,arrowPos=ccp(490,150+i5_space),showGirl=false,toStepId=31},
    -- 等待生成（等待点击加速）
    {stepId=31,clickRect=CCRectMake(486,742+i5_space,120,120),hasCloseBtn=true,hasPanle=true,panlePos=ccp(10,450+i5_space),clickToNext=false,arrowDirect=2,arrowPos=ccp(545,630+i5_space),showGirl=false,toStepId=32},
    -- 生成完成，关闭造船厂面板
    {stepId=32,clickRect=CCRectMake(485,955+i5_space,165,100),hasCloseBtn=true,hasPanle=true,panlePos=ccp(10,600+i5_space),clickToNext=false,arrowDirect=3,arrowPos=ccp(405,865+i5_space),showGirl=false,toStepId=33},
    -- 等待点击关卡按钮
    {stepId=33,clickRect=CCRectMake(113,-13,130,130),hasCloseBtn=true,hasPanle=true,panlePos=ccp(10,350),clickToNext=false,arrowDirect=1,arrowPos=ccp(177,235),toStepId=34},
    -- 等待选择第一章
    {stepId=34,clickRect=CCRectMake(20,396+i5_space,600,185),hasCloseBtn=true,hasPanle=true,panlePos=ccp(10,110+i5_space),clickToNext=false,arrowDirect=2,arrowPos=ccp(330,290+i5_space),showGirl=false,toStepId=35},
    -- 等待点击第五关关卡图标
    {stepId=35,clickRect=CCRectMake(222,685,190,180),hasCloseBtn=true,hasPanle=true,panlePos=ccp(10,400),clickToNext=false,arrowDirect=2,arrowPos=ccp(320,570),showGirl=false,toStepId=36},
    -- 等待选择最大战力
    {stepId=36,clickRect=CCRectMake(226,-79+i5_space,185,140),hasCloseBtn=true,hasPanle=true,panlePos=ccp(10,235+i5_space),clickToNext=false,arrowDirect=1,arrowPos=ccp(320,150+i5_space),showGirl=false,toStepId=37},
    -- 等待点击进攻按钮
    {stepId=37,clickRect=CCRectMake(426,-79+i5_space,185,140),hasCloseBtn=true,hasPanle=true,panlePos=ccp(10,235+i5_space),clickToNext=false,arrowDirect=1,arrowPos=ccp(520,150+i5_space),showGirl=false,toStepId=38},
    -- 第五关战斗
    {stepId=38,clickRect=nil,hasCloseBtn=false,hasPanle=false,panlePos=nil,clickToNext=false,arrowDirect=1,arrowPos=nil,toStepId=39},
    -- 第五关战斗结果面板
    {stepId=39,clickRect=CCRectMake(219,210+i5_space,200,100),hasCloseBtn=false,hasPanle=false,panlePos=ccp(10,550+i5_space),clickToNext=false,arrowDirect=1,arrowPos=ccp(320,430+i5_space),showBlockBg = false,toStepId=40},
    -- 等待点击第六关关卡图标
    {stepId=40,clickRect=CCRectMake(235,527,190,170),hasCloseBtn=true,hasPanle=true,panlePos=ccp(10,200),clickToNext=false,arrowDirect=2,arrowPos=ccp(335,415),showGirl=false,toStepId=41},
    --等待选择最大战力
    {stepId=41,clickRect=CCRectMake(226,-79+i5_space,185,140),hasCloseBtn=true,hasPanle=true,panlePos=ccp(10,235+i5_space),clickToNext=false,arrowDirect=1,arrowPos=ccp(320,150+i5_space),showGirl=false,toStepId=42},
    -- 等待点击进攻按钮
    {stepId=42,clickRect=CCRectMake(426,-79+i5_space,185,140),hasCloseBtn=true,hasPanle=true,panlePos=ccp(10,235+i5_space),clickToNext=false,arrowDirect=1,arrowPos=ccp(520,150+i5_space),showGirl=false,toStepId=43},
    -- 第六关战斗
    {stepId=43,clickRect=nil,hasCloseBtn=false,hasPanle=false,panlePos=nil,clickToNext=false,arrowDirect=1,arrowPos=nil,toStepId=44},
    --第六关战斗结果面板
    {stepId=44,clickRect=CCRectMake(219,210+i5_space,200,100),hasCloseBtn=false,hasPanle=false,panlePos=ccp(10,550+i5_space),clickToNext=false,arrowDirect=1,arrowPos=ccp(320,430+i5_space),showBlockBg = false,toStepId=45},
    --NPC对话
    {stepId=45,clickRect=CCRectMake(295,-13,130,130),hasCloseBtn=false,hasPanle=true,panlePos=ccp(10,350),clickToNext=true,arrowDirect=1,arrowPos=ccp(368,200),showBlockBg = false,toStepId=55},
    --end
    {stepId=46,clickRect=nil,hasCloseBtn=false,hasPanle=false,panlePos=ccp(10,400+i5_space),clickToNext=false,arrowDirect=1,arrowPos=ccp(100,100),showGirl=false,delayTime=0.2,toStepId=47},
    {stepId=47,clickRect=nil,hasCloseBtn=false,hasPanle=false,panlePos=ccp(10,400),clickToNext=false,arrowDirect=1,arrowPos=ccp(100,100),toStepId=53},
    {stepId=48,clickRect=CCRectMake(219,241+i5_space,200,100),hasCloseBtn=true,hasPanle=true,panlePos=ccp(10,550+i5_space),clickToNext=false,arrowDirect=1,arrowPos=ccp(320,450+i5_space),toStepId=49},

    {stepId=49,clickRect=CCRectMake(160,470,150,122),hasCloseBtn=true,hasPanle=true,panlePos=ccp(10,100),clickToNext=false,arrowDirect=4,arrowPos=ccp(410,525),toStepId=50},
    {stepId=50,clickRect=CCRectMake(226,-59+i5_space,185,100),hasCloseBtn=true,hasPanle=true,panlePos=ccp(10,400+i5_space),clickToNext=false,arrowDirect=1,arrowPos=ccp(320,150+i5_space),toStepId=51},
    {stepId=51,clickRect=CCRectMake(426,-59+i5_space,185,100),hasCloseBtn=true,hasPanle=true,panlePos=ccp(10,400+i5_space),clickToNext=false,arrowDirect=1,arrowPos=ccp(520,150+i5_space),delayTime=0.2,toStepId=52},
    {stepId=52,clickRect=nil,hasCloseBtn=false,hasPanle=false,panlePos=ccp(10,400),clickToNext=false,arrowDirect=1,arrowPos=ccp(100,100),toStepId=53},
    {stepId=53,clickRect=CCRectMake(219,241+i5_space,200,100),hasCloseBtn=true,hasPanle=true,panlePos=ccp(10,550+i5_space),clickToNext=false,arrowDirect=1,arrowPos=ccp(320,450+i5_space),toStepId=54},
    {stepId=54,clickRect=nil,hasCloseBtn=false,hasPanle=false,panlePos=ccp(10,550+i5_space),clickToNext=false,arrowDirect=1,arrowPos=ccp(320,450+i5_space),toStepId=55},
    {stepId=55,clickRect=nil,hasCloseBtn=false,hasPanle=false,panlePos=ccp(10,400+i5_space),clickToNext=false,arrowDirect=1,arrowPos=ccp(100,100),showGirl=false,delayTime=0.2,toStepId=nil},
}