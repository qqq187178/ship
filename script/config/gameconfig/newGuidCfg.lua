
--stepId=步骤ID ,clickRect=可点击区域,hasCloseBtn=是否有关闭按钮,hasPanle=是否有面板,panlePos=面板坐标,clickToNext=点击屏幕进入下一步？ arrowDirect=1:向下 2:向上 3:右上    delayTime 可以不配置，显示引导面板的延迟时间 showGirl=是否显示小秘书 arrowPos = nil 时不显示箭头 showBlockBg 是否显示黑色背景遮盖(true 不显示clip，显示黑色背景 nil 显示clip 不显示黑色背景  false 不显示clip 不显示黑色迷雾效果 )

i5_space=0
newGuidCfg={
    --npc对话
    {stepId=1,clickRect=nil,hasCloseBtn=false,hasPanle=false,panlePos=ccp(10,400+i5_space),clickToNext=false,arrowDirect=1,arrowPos=nil,showGirl=false,toStepId=2},
    -- 点击资源位，铁矿
    {stepId=2,clickRect=CCRectMake(292,572+i5_space,150,130),hasCloseBtn=true,hasPanle=true,panlePos=ccp(10,200+i5_space),clickToNext=false,arrowDirect=2,arrowPos=ccp(365,435+i5_space),portFocus=ccp(-1192,-121),toStepId=3},
    -- 选择铁矿厂
    {stepId=3,clickRect=CCRectMake(20,650+80+i5_space,600,170),hasCloseBtn=true,hasPanle=true,panlePos=ccp(10,200+i5_space),clickToNext=false,arrowDirect=2,arrowPos=ccp(330,580+i5_space),toStepId=4},
    --等待点击”建造“
    {stepId=4,clickRect=CCRectMake(398,11+i5_space,200,140),hasCloseBtn=true,hasPanle=true,panlePos=ccp(10,400+i5_space),clickToNext=false,arrowDirect=1,arrowPos=ccp(500,245+i5_space),toStepId=5},
    --等待点击指挥中心建筑图标
    {stepId=5,clickRect=CCRectMake(115,565,260,200),hasCloseBtn=true,hasPanle=true,panlePos=ccp(10,250),clickToNext=false,arrowDirect=2,arrowPos=ccp(245,435),showGirl=false,portFocus=ccp(-60,-646),toStepId=6},
    -- 等待点击“升级”按钮
    {stepId=6,clickRect=CCRectMake(395,38+i5_space,200,140),hasCloseBtn=true,hasPanle=true,panlePos=ccp(10,400+i5_space),clickToNext=false,arrowDirect=1,arrowPos=ccp(500,275+i5_space),toStepId=7},
    -- 等待关闭指挥中心面板 
    {stepId=7,clickRect=CCRectMake(485,870+i5_space,165,100),hasCloseBtn=true,hasPanle=true,panlePos=ccp(10,600+i5_space),clickToNext=false,arrowDirect=3,arrowPos=ccp(405,765+i5_space),showGirl=false,toStepId=8},
    --等待点击造船厂
    {stepId=8,clickRect=CCRectMake(418,280,200,150),hasCloseBtn=true,hasPanle=true,panlePos=ccp(10,600),clickToNext=false,arrowDirect=1,arrowPos=ccp(520,550),showGirl=false,portFocus=ccp(-195,-460),toStepId=9},
    -- 等待点击“生产”页签
    {stepId=9,clickRect=CCRectMake(208,780+i5_space,222,125),hasCloseBtn=true,hasPanle=true,panlePos=ccp(10,480+i5_space),clickToNext=false,arrowDirect=2,arrowPos=ccp(320,680+i5_space),showGirl=false,toStepId=10},
    --选择轻型战列舰
    {stepId=10,clickRect=CCRectMake(20,645+i5_space,600,150),hasCloseBtn=true,hasPanle=true,panlePos=ccp(10,330+i5_space),clickToNext=false,arrowDirect=2,arrowPos=ccp(320,530+i5_space),showGirl=false,toStepId=11},
    -- 等待点击生产按钮
    {stepId=11,clickRect=CCRectMake(386,32+i5_space,207,98),hasCloseBtn=true,hasPanle=true,panlePos=ccp(10,400+i5_space),clickToNext=false,arrowDirect=1,arrowPos=ccp(490,275+i5_space),showGirl=false,toStepId=12},
    -- 等待生成（等待点击加速）
    {stepId=12,clickRect=CCRectMake(489,657+i5_space,120,120),hasCloseBtn=true,hasPanle=true,panlePos=ccp(10,350+i5_space),clickToNext=false,arrowDirect=2,arrowPos=ccp(545,545+i5_space),showGirl=false,toStepId=13},
    -- 生成完成，关闭造船厂面板
    {stepId=13,clickRect=CCRectMake(485,870+i5_space,165,100),hasCloseBtn=true,hasPanle=true,panlePos=ccp(10,600+i5_space),clickToNext=false,arrowDirect=3,arrowPos=ccp(405,765+i5_space),showGirl=false,toStepId=14},
    -- 等待点击关卡按钮
    {stepId=14,clickRect=CCRectMake(113,-13,130,130),hasCloseBtn=true,hasPanle=true,panlePos=ccp(10,350),clickToNext=false,arrowDirect=1,arrowPos=ccp(177,235),toStepId=15},
    -- 等待选择第一章
    {stepId=15,clickRect=CCRectMake(20,310+i5_space,600,185),hasCloseBtn=true,hasPanle=true,panlePos=ccp(10,50+i5_space),clickToNext=false,arrowDirect=2,arrowPos=ccp(320,200+i5_space),showGirl=false,toStepId=16},
     -- 等待点击第一关关卡
    {stepId=16,clickRect=CCRectMake(93,153,170,162),hasCloseBtn=false,hasPanle=true,panlePos=ccp(10,500+i5_space),clickToNext=false,arrowDirect=1,arrowPos=ccp(180,410),showGirl=false,toStepId=17},
    -- 第一关战斗
    {stepId=17,clickRect=nil,hasCloseBtn=false,hasPanle=false,panlePos=nil,clickToNext=false,arrowDirect=1,arrowPos=nil,toStepId=18},
    -- 第一关战斗结束面板
    {stepId=18,clickRect=CCRectMake(219,210+i5_space,200,100),hasCloseBtn=false,hasPanle=true,panlePos=ccp(10,640+i5_space),clickToNext=false,arrowDirect=1,arrowPos=ccp(320,430+i5_space),showBlockBg = false,showGirl=false,toStepId=19},
    
    -- 等待点击角色信息区
    {stepId=19,clickRect=CCRectMake(-5,785+i5_space*2,130,175),hasCloseBtn=true,hasPanle=true,panlePos=ccp(10,450+i5_space*2),clickToNext=false,arrowDirect=6,arrowPos=ccp(210,695+i5_space*2),showGirl=false,toStepId=20},
    -- 等待点击升级“统率”
    {stepId=20,clickRect=CCRectMake(495,255+i5_space,130,130),hasCloseBtn=true,hasPanle=true,panlePos=ccp(10,600+i5_space),clickToNext=false,arrowDirect=1,arrowPos=ccp(550,510+i5_space),showGirl=false,toStepId=21},--调整
    -- 等待点击“技能”页签
    {stepId=21,clickRect=CCRectMake(220,785+i5_space,200,110),hasCloseBtn=true,hasPanle=true,panlePos=ccp(10,480+i5_space),clickToNext=false,arrowDirect=2,arrowPos=ccp(320,685+i5_space),showGirl=false,toStepId=22},--调整
    --等待点击升级“命中”
    {stepId=22,clickRect=CCRectMake(484,626+i5_space,130,130),hasCloseBtn=true,hasPanle=true,panlePos=ccp(10,350+i5_space),clickToNext=false,arrowDirect=2,arrowPos=ccp(550,545+i5_space),showGirl=false,toStepId=23},
    --等待关闭玩家信息面板
    {stepId=23,clickRect=CCRectMake(485,870+i5_space,165,100),hasCloseBtn=true,hasPanle=true,panlePos=ccp(10,600+i5_space),clickToNext=false,arrowDirect=3,arrowPos=ccp(415,765+i5_space),showGirl=false,toStepId=24},
    --等待点击“关卡”按钮
    {stepId=24,clickRect=CCRectMake(110,-13,130,130),hasCloseBtn=true,hasPanle=true,panlePos=ccp(10,350),clickToNext=false,arrowDirect=1,arrowPos=ccp(177,235),showGirl=false,toStepId=25},
    -- 等待选择第一章
    {stepId=25,clickRect=CCRectMake(20,310+i5_space,600,185),hasCloseBtn=true,hasPanle=true,panlePos=ccp(10,50+i5_space),clickToNext=false,arrowDirect=2,arrowPos=ccp(320,200+i5_space),showGirl=false,toStepId=26},
    -- 等待点击第二关关卡
    {stepId=26,clickRect=CCRectMake(235,275,170,160),hasCloseBtn=false,hasPanle=true,panlePos=ccp(10,640+i5_space),clickToNext=false,arrowDirect=1,arrowPos=ccp(320,540),showGirl=false,toStepId=27},
    --等待选择最大战力
    {stepId=27,clickRect=CCRectMake(226,10+i5_space,185,140),hasCloseBtn=true,hasPanle=true,panlePos=ccp(10,295+i5_space),clickToNext=false,arrowDirect=1,arrowPos=ccp(320,250+i5_space),showGirl=false,toStepId=28},
    -- 等待点击进攻按钮
    {stepId=28,clickRect=CCRectMake(426,10+i5_space,185,140),hasCloseBtn=true,hasPanle=true,panlePos=ccp(10,295+i5_space),clickToNext=false,arrowDirect=1,arrowPos=ccp(520,250+i5_space),showGirl=false,toStepId=29},
    -- 第二关战斗
    {stepId=29,clickRect=nil,hasCloseBtn=false,hasPanle=false,panlePos=nil,clickToNext=false,arrowDirect=1,arrowPos=nil,toStepId=30},
    -- 第二关战斗结束面板
    {stepId=30,clickRect=CCRectMake(219,210+i5_space,200,100),hasCloseBtn=false,hasPanle=true,panlePos=ccp(10,640+i5_space),clickToNext=false,arrowDirect=1,arrowPos=ccp(320,430+i5_space),showBlockBg = false,showGirl=false,toStepId=31},
    --NPC对话
    {stepId=31,clickRect=CCRectMake(295,-13,130,130),hasCloseBtn=false,hasPanle=true,panlePos=ccp(10,350),clickToNext=true,arrowDirect=1,arrowPos=ccp(368,200),showBlockBg = false,toStepId=55},

     -- 剧情结束后虚拟战斗战斗
    {stepId=32,clickRect=nil,hasCloseBtn=false,hasPanle=false,panlePos=ccp(10,400+i5_space),clickToNext=false,arrowDirect=1,arrowPos=nil,showGirl=false,toStepId=2},
    --end
}
