
--stepId=步骤ID ,clickRect=可点击区域,hasCloseBtn=是否有关闭按钮,hasPanle=是否有面板,panlePos=面板坐标,clickToNext=点击屏幕进入下一步？ arrowDirect=1:向下 2:向上 3:右上    delayTime 可以不配置，显示引导面板的延迟时间 showGirl=是否显示小秘书(0 不显示 1 男 2 女) arrowPos = nil 时不显示箭头 hideBlockBg 是否隐藏黑色背景遮盖

i5_space=90
newGuidCfg={
    --npc对话
    {stepId=1,clickRect=nil,hasCloseBtn=false,hasPanle=false,panlePos=ccp(10,400+i5_space),clickToNext=false,arrowDirect=1,arrowPos=nil,toStepId=2},

    ----------------start--攻打关卡第一关---------------------------------------------------------
    -- 等待点击第一关关卡(一上来就打开关卡信息面板)
    {stepId=2,clickRect=CCRectMake(93,153,170,162),hasCloseBtn=true,hasPanle=true,panlePos=ccp(10,400+i5_space),clickToNext=false,arrowDirect=1,arrowPos=ccp(178,410),showGirl=2,toStepId=4},--这里直接到第4步，第3步不要了
    --剧情提示
    {stepId=3,toStepId=nil},
    -- 等待选择最大战力
    {stepId=4,clickRect=CCRectMake(226,-79+i5_space,185,140),hasCloseBtn=true,hasPanle=true,panlePos=ccp(10,235+i5_space),clickToNext=false,arrowDirect=1,arrowPos=ccp(318,255),toStepId=5},
    -- 等待点击进攻按钮
    {stepId=5,clickRect=CCRectMake(426,-79+i5_space,185,140),hasCloseBtn=true,hasPanle=false,panlePos=ccp(10,235+i5_space),clickToNext=false,arrowDirect=1,arrowPos=ccp(518,255),toStepId=6},
    -- 第一关战斗
    {stepId=6,clickRect=nil,hasCloseBtn=false,hasPanle=false,panlePos=nil,clickToNext=false,arrowDirect=1,arrowPos=nil,toStepId=7},
    -- 第一关战斗结束面板
    {stepId=7,clickRect=CCRectMake(219,210+i5_space,200,100),hasCloseBtn=true,hasPanle=true
    ,panleArrow=1,panlePos=ccp(10,180),clickToNext=false,arrowDirect=1,arrowPos=ccp(319,430+i5_space),toStepId=8},

    ----------------end--攻打关卡第一关---------------------------------------------------------
    
    ----------------start--造船-----------------------------------------------------------------
    --等待点击造船厂
    {stepId=8,clickRect=CCRectMake(362,390,200,150),hasCloseBtn=true,hasPanle=true,panlePos=ccp(10,720),clickToNext=false,arrowDirect=1,arrowPos=ccp(460,650),showGirl=2,portFocus=ccp(-245,-350),toStepId=9},
    -- 等待点击“生产”页签
    {stepId=9,clickRect=CCRectMake(208,860+i5_space,222,125),hasCloseBtn=true,hasPanle=true,panleArrow=1,panlePos=ccp(10,650+i5_space),clickToNext=false,arrowDirect=2,arrowPos=ccp(320,720+i5_space),toStepId=10},
    --选择轻型战列舰
    {stepId=10,clickRect=CCRectMake(20,730+i5_space,600,150),hasCloseBtn=true,hasPanle=true,panleArrow=1,panlePos=ccp(10,500+i5_space),clickToNext=false,arrowDirect=2,arrowPos=ccp(320,580+i5_space),toStepId=11},
    -- 等待点击生产按钮
    {stepId=11,clickRect=CCRectMake(386,-59+i5_space,207,100),hasCloseBtn=true,hasPanle=true,panlePos=ccp(10,300+i5_space),clickToNext=false,arrowDirect=1,arrowPos=ccp(490,280),toStepId=12},
    -- 等待生成（等待点击加速）
    {stepId=12,clickRect=CCRectMake(486,742+i5_space,120,120),hasCloseBtn=true,hasPanle=true,panleArrow=1,panlePos=ccp(10,580+i5_space),clickToNext=false,arrowDirect=2,arrowPos=ccp(545,630+i5_space),toStepId=13},
    -- 生成完成，关闭造船厂面板
    {stepId=13,clickRect=CCRectMake(485,955+i5_space,165,100),hasCloseBtn=true,hasPanle=false,clickToNext=false,arrowDirect=3,arrowPos=ccp(425,885+i5_space),toStepId=14},

    ----------------end--造船---------------------------------------------------------

    ----------------start--攻打关卡第二关和第三关-----------------------------------------
    --等待点击“关卡”按钮
    {stepId=14,clickRect=CCRectMake(110,-13,130,130),hasCloseBtn=true,hasPanle=true,panlePos=ccp(10,350),clickToNext=false,arrowDirect=1,arrowPos=ccp(178,220),showGirl=2,toStepId=15},
    -- 等待选择第一章
    {stepId=15,clickRect=CCRectMake(20,396+i5_space,600,185),hasCloseBtn=true,hasPanle=false,clickToNext=false,arrowDirect=2,arrowPos=ccp(320,295+i5_space),toStepId=16},
    -- 等待点击第二关关卡
    {stepId=16,clickRect=CCRectMake(235,275,170,160),hasCloseBtn=true,hasPanle=true,panlePos=ccp(10,520+i5_space),clickToNext=false,arrowDirect=1,arrowPos=ccp(320,540),toStepId=17},
    -- 第二关战斗
    {stepId=17,clickRect=nil,hasCloseBtn=false,hasPanle=false,panlePos=nil,clickToNext=false,arrowDirect=1,arrowPos=nil,toStepId=18},
    -- 第二关战斗结束面板
    {stepId=18,clickRect=CCRectMake(219,210+i5_space,200,100),hasCloseBtn=true,hasPanle=false,clickToNext=false,arrowDirect=1,arrowPos=ccp(319,430+i5_space),toStepId=19},
    -- 等待点击第三关关卡
    {stepId=19,clickRect=CCRectMake(155,450,170,162),hasCloseBtn=true,hasPanle=true,panleArrow=1,panlePos=ccp(10,250),clickToNext=false,arrowDirect=2,arrowPos=ccp(240,350),toStepId=20},
    -- 第三关战斗
    {stepId=20,clickRect=nil,hasCloseBtn=false,hasPanle=false,panlePos=nil,clickToNext=false,arrowDirect=1,arrowPos=nil,toStepId=21},
    -- 第三关战斗结束面板
    {stepId=21,clickRect=CCRectMake(219,210+i5_space,200,100),hasCloseBtn=true,hasPanle=false,clickToNext=false,arrowDirect=1,arrowPos=ccp(319,430+i5_space),toStepId=22},
    --弹出第三关通关奖励面板，等待点击前往装配按钮
    {stepId=22,clickRect=CCRectMake(380,230+i5_space,200,100),hasCloseBtn=true,hasPanle=true,panleArrow=1,panlePos=ccp(10,150),clickToNext=false,arrowDirect=2,arrowPos=ccp(480,200),hideBlockBg=true,toStepId=23},
    ----------------end--攻打关卡第二关和第三关------------------------------------------
    

    ----------------start--升级统率---------------------------------------------------------
    -- 等待点击升级“统率”
    {stepId=23,clickRect=CCRectMake(495,340+i5_space,130,130),hasCloseBtn=true,hasPanle=true,panlePos=ccp(10,600+i5_space),clickToNext=false,arrowDirect=1,arrowPos=ccp(560,540+i5_space),showGirl=2,toStepId=24},
    --等待关闭玩家信息面板
    {stepId=24,clickRect=CCRectMake(485,955+i5_space,165,100),hasCloseBtn=true,hasPanle=false,clickToNext=false,arrowDirect=3,arrowPos=ccp(425,885+i5_space),toStepId=25},
    ----------------end--升级统率---------------------------------------------------------
   

    ----------------start--攻打关卡第四关---------------------------------------------------
    --等待点击“关卡”按钮
    {stepId=25,clickRect=CCRectMake(110,-13,130,130),hasCloseBtn=true,hasPanle=true,panlePos=ccp(10,350),clickToNext=false,arrowDirect=1,arrowPos=ccp(178,220),toStepId=26},
    -- 等待选择第一章
    {stepId=26,clickRect=CCRectMake(20,396+i5_space,600,185),hasCloseBtn=true,hasPanle=false,clickToNext=false,arrowDirect=2,arrowPos=ccp(320,295+i5_space),toStepId=27},
    -- 等待点击第四关关卡
    {stepId=27,clickRect=CCRectMake(93,683,170,162),hasCloseBtn=true,hasPanle=true,panleArrow=1,panlePos=ccp(10,300+i5_space),clickToNext=false,arrowDirect=6,arrowPos=ccp(320,620),showGirl=2,toStepId=28},
    -- 等待点击进攻按钮
    {stepId=28,clickRect=CCRectMake(426,-79+i5_space,185,140),hasCloseBtn=true,hasPanle=false,panlePos=ccp(10,235+i5_space),clickToNext=false,arrowDirect=1,arrowPos=ccp(518,255),showGirl=2,toStepId=29},
   -- 第四关战斗
    {stepId=29,clickRect=nil,hasCloseBtn=false,hasPanle=false,panlePos=nil,clickToNext=false,arrowDirect=1,arrowPos=nil,toStepId=30},
    -- 第四关战斗结束面板
    {stepId=30,clickRect=CCRectMake(219,210+i5_space,200,100),hasCloseBtn=true,hasPanle=false,panlePos=ccp(10,610+i5_space),clickToNext=false,arrowDirect=1,arrowPos=ccp(319,430+i5_space),showGirl=2,toStepId=31},
    ----------------end--攻打关卡第四关---------------------------------------------------------
    
    ----------------start--升级指挥中心---------------------------------------------------------
     --等待点击指挥中心建筑图标
    {stepId=31,clickRect=CCRectMake(200,750,200,200),hasCloseBtn=true,hasPanle=true,panleArrow=1,panlePos=ccp(10,580),clickToNext=false,arrowDirect=2,arrowPos=ccp(295,655),showGirl=2,portFocus=ccp(0,-470),toStepId=32},
    -- 等待点击“升级”按钮
    {stepId=32,clickRect=CCRectMake(395,125+i5_space,200,140),hasCloseBtn=true,hasPanle=true,panlePos=ccp(10,500+i5_space),clickToNext=false,arrowDirect=1,arrowPos=ccp(500,400+i5_space),toStepId=33},
    -- 等待点击“加速”按钮
    {stepId=33,clickRect=CCRectMake(395,125+i5_space,200,140),hasCloseBtn=true,hasPanle=true,panlePos=ccp(10,500+i5_space),clickToNext=false,arrowDirect=1,arrowPos=ccp(500,400+i5_space),toStepId=34},
    -- 等待关闭指挥中心面板 
    {stepId=34,clickRect=CCRectMake(485,955+i5_space,165,100),hasCloseBtn=true,hasPanle=true,panleArrow=1,panlePos=ccp(10,800+i5_space),clickToNext=false,arrowDirect=3,arrowPos=ccp(425,885+i5_space),toStepId=35},
    ----------------end--升级指挥中心---------------------------------------------------------

    ----------------start--建造铁矿厂---------------------------------------------------------
    -- 点击资源位，铁矿
    {stepId=35,clickRect=CCRectMake(293,485+i5_space,150,130),hasCloseBtn=true,hasPanle=true,panleArrow=1,panlePos=ccp(10,300+i5_space),clickToNext=false,arrowDirect=2,arrowPos=ccp(370,370+i5_space),portFocus=ccp(-697,-470),showGirl=2,toStepId=36},
    -- 选择铁矿厂
    {stepId=36,clickRect=CCRectMake(20,650+80+i5_space,600,170),hasCloseBtn=true,hasPanle=true,panleArrow=1,panlePos=ccp(10,500+i5_space),clickToNext=false,arrowDirect=2,arrowPos=ccp(330,580+i5_space),toStepId=37},
    --等待点击”建造“
    {stepId=37,clickRect=CCRectMake(398,131+i5_space,200,140),hasCloseBtn=true,hasPanle=false,clickToNext=false,arrowDirect=1,arrowPos=ccp(498,400+i5_space),toStepId=38},
    ----------------end--建造铁矿厂---------------------------------------------------------

    
    ----------------start--领取任务奖励------------------------------------------
    {stepId=38,clickRect=CCRectMake(31,150,140,140),hasCloseBtn=true,hasPanle=true,panlePos=ccp(10,520),clickToNext=false,arrowDirect=1,arrowPos=ccp(101,380),showGirl=2,toStepId=39},
    ----------------end--领取任务奖励--------------------------------------------------------

    --NPC对话
    {stepId=39,clickRect=nil,hasCloseBtn=false,hasPanle=true,panlePos=ccp(10,350),clickToNext=true,arrowDirect=1,arrowPos=nil,showGirl=2,toStepId=55},

}
