
--stepId=步骤ID ,clickRect=可点击区域,hasCloseBtn=是否有关闭按钮,hasPanle=是否有面板,panlePos=面板坐标,clickToNext=点击屏幕进入下一步？ arrowDirect=1:向下 2:向上 3:右上    delayTime 可以不配置，显示引导面板的延迟时间 showGirl=是否显示小秘书 arrowPos = nil 时不显示箭头 showBlockBg 是否显示黑色背景遮盖(true 不显示clip，显示黑色背景 nil 显示clip 不显示黑色背景  false 不显示clip 不显示黑色迷雾效果 )
local resIphoneXPosX = 0
local resIphoneXPosY = 0
if G_isIphoneX() == true then
    i5_space=204
    resIphoneXPosX = 0
    resIphoneXPosY = 112
else
    i5_space=90
end
newGuidCfg={
    --npc对话
    {stepId=1,clickRect=nil,hasCloseBtn=false,hasPanle=false,panlePos=ccp(10,400+i5_space),clickToNext=false,arrowDirect=1,arrowPos=nil,showGirl=false,toStepId=2},
    -- 点击资源位，铁矿
    {stepId=2,clickRect=CCRectMake(293,485+i5_space,150,130),hasCloseBtn=true,hasPanle=true,panlePos=ccp(10,150+i5_space),clickToNext=false,arrowDirect=2,arrowPos=ccp(370,365+i5_space),portFocus=ccp(-1191+resIphoneXPosX,-119+resIphoneXPosY),toStepId=3},
    -- 选择铁矿厂
    {stepId=3,clickRect=CCRectMake(20,650+80+i5_space,600,170),hasCloseBtn=true,hasPanle=true,panlePos=ccp(10,200+i5_space),clickToNext=false,arrowDirect=2,arrowPos=ccp(330,580+i5_space),toStepId=4},
    --等待点击”建造“
    {stepId=4,clickRect=CCRectMake(398,221,200,140),hasCloseBtn=true,hasPanle=true,panlePos=ccp(10,400+i5_space),clickToNext=false,arrowDirect=1,arrowPos=ccp(500,455),toStepId=5},
    --等待点击指挥中心建筑图标
    {stepId=5,clickRect=CCRectMake(200,660+i5_space,200,200),hasCloseBtn=true,hasPanle=true,panlePos=ccp(10,380),clickToNext=false,arrowDirect=2,arrowPos=ccp(295,515+i5_space),showGirl=false,portFocus=ccp(0,-470),toStepId=6},
    -- 等待点击“升级”按钮
    {stepId=6,clickRect=CCRectMake(395,125+i5_space,200,140),hasCloseBtn=true,hasPanle=true,panlePos=ccp(10,450+i5_space),clickToNext=false,arrowDirect=1,arrowPos=ccp(500,350+i5_space),toStepId=7},
    -- 等待关闭指挥中心面板 
    {stepId=7,clickRect=CCRectMake(485,955+i5_space,165,100),hasCloseBtn=true,hasPanle=true,panlePos=ccp(10,600+i5_space),clickToNext=false,arrowDirect=3,arrowPos=ccp(405,865+i5_space),showGirl=false,toStepId=8},
    --等待点击造船厂
    {stepId=8,clickRect=CCRectMake(362,390,200,150),hasCloseBtn=true,hasPanle=true,panlePos=ccp(10,720),clickToNext=false,arrowDirect=1,arrowPos=ccp(460,650),showGirl=false,portFocus=ccp(-245,-350),toStepId=9},
    -- 等待点击“生产”页签
    {stepId=9,clickRect=CCRectMake(208,860+i5_space,222,125),hasCloseBtn=true,hasPanle=true,panlePos=ccp(10,280+i5_space),clickToNext=false,arrowDirect=2,arrowPos=ccp(320,720+i5_space),showGirl=false,toStepId=10},
    --选择轻型战列舰
    {stepId=10,clickRect=CCRectMake(20,730+i5_space,600,150),hasCloseBtn=true,hasPanle=true,panlePos=ccp(10,420+i5_space),clickToNext=false,arrowDirect=2,arrowPos=ccp(320,620+i5_space),showGirl=false,toStepId=11},
    -- 等待点击生产按钮
    {stepId=11,clickRect=CCRectMake(386,31,207,100),hasCloseBtn=true,hasPanle=true,panlePos=ccp(10,400+i5_space),clickToNext=false,arrowDirect=1,arrowPos=ccp(490,240),showGirl=false,toStepId=12},
    -- 等待生成（等待点击加速）
    {stepId=12,clickRect=CCRectMake(486,742+i5_space,120,120),hasCloseBtn=true,hasPanle=true,panlePos=ccp(10,450+i5_space),clickToNext=false,arrowDirect=2,arrowPos=ccp(545,630+i5_space),showGirl=false,toStepId=13},
    -- 生成完成，关闭造船厂面板
    {stepId=13,clickRect=CCRectMake(485,955+i5_space,165,100),hasCloseBtn=true,hasPanle=true,panlePos=ccp(10,600+i5_space),clickToNext=false,arrowDirect=3,arrowPos=ccp(405,865+i5_space),showGirl=false,toStepId=14},

    -- 等待点击关卡按钮
    {stepId=14,clickRect=CCRectMake(113,-13,130,130),hasCloseBtn=true,hasPanle=true,panlePos=ccp(10,350),clickToNext=false,arrowDirect=1,arrowPos=ccp(177,235),toStepId=15},
   -- 等待选择第一章
    {stepId=15,clickRect=CCRectMake(20,396+i5_space,600,185),hasCloseBtn=true,hasPanle=true,panlePos=ccp(10,110+i5_space),clickToNext=false,arrowDirect=2,arrowPos=ccp(320,290+i5_space),showGirl=false,toStepId=16},
    -- 等待点击第一关关卡
    {stepId=16,clickRect=CCRectMake(93,G_isIphoneX() == true and 303 or 153,170,162),hasCloseBtn=false,hasPanle=true,panlePos=ccp(10,400+i5_space),clickToNext=false,arrowDirect=1,arrowPos=ccp(180,320+i5_space),showGirl=false,toStepId=17},
    -- 第一关战斗
    {stepId=17,clickRect=nil,hasCloseBtn=false,hasPanle=false,panlePos=nil,clickToNext=false,arrowDirect=1,arrowPos=nil,toStepId=18},
    -- 第一关战斗结束面板
    {stepId=18,clickRect=CCRectMake(219,255+i5_space/2,200,100),hasCloseBtn=false,hasPanle=true,panlePos=ccp(10,580+i5_space),clickToNext=false,arrowDirect=1,arrowPos=ccp(320,475+i5_space/2),showBlockBg = false,showGirl=false,toStepId=19},
    -- 等待点击角色信息区
    {stepId=19,clickRect=CCRectMake(-5,875+i5_space,130,175),hasCloseBtn=true,hasPanle=true,panlePos=ccp(10,540+i5_space),clickToNext=false,arrowDirect=6,arrowPos=ccp(210,785+i5_space),showGirl=false,toStepId=20},
    -- 等待点击升级“统率”
    {stepId=20,clickRect=CCRectMake(495,340+i5_space,130,130),hasCloseBtn=true,hasPanle=true,panlePos=ccp(10,600+i5_space),clickToNext=false,arrowDirect=1,arrowPos=ccp(560,545+i5_space),showGirl=false,toStepId=21},
    -- 等待点击“技能”页签
    {stepId=21,clickRect=CCRectMake(220,870+i5_space,200,110),hasCloseBtn=true,hasPanle=true,panlePos=ccp(10,480+i5_space),clickToNext=false,arrowDirect=2,arrowPos=ccp(320,765+i5_space),showGirl=false,toStepId=22},
    --等待点击升级“命中”
    {stepId=22,clickRect=CCRectMake(484,720+i5_space,130,130),hasCloseBtn=true,hasPanle=true,panlePos=ccp(10,450+i5_space),clickToNext=false,arrowDirect=2,arrowPos=ccp(550,615+i5_space),showGirl=false,toStepId=23},
    --等待关闭玩家信息面板
    {stepId=23,clickRect=CCRectMake(485,955+i5_space,165,100),hasCloseBtn=true,hasPanle=true,panlePos=ccp(10,600+i5_space),clickToNext=false,arrowDirect=3,arrowPos=ccp(415,865+i5_space),showGirl=false,toStepId=24},
    --等待点击“关卡”按钮
    {stepId=24,clickRect=CCRectMake(110,-13,130,130),hasCloseBtn=true,hasPanle=true,panlePos=ccp(10,350),clickToNext=false,arrowDirect=1,arrowPos=ccp(177,235),showGirl=false,toStepId=25},
    -- 等待选择第一章
    {stepId=25,clickRect=CCRectMake(20,396+i5_space,600,185),hasCloseBtn=true,hasPanle=true,panlePos=ccp(10,110+i5_space),clickToNext=false,arrowDirect=2,arrowPos=ccp(320,290+i5_space),showGirl=false,toStepId=26},
    -- 等待点击第二关关卡
    {stepId=26,clickRect=CCRectMake(235,G_isIphoneX() == true and 425 or 275,170,160),hasCloseBtn=false,hasPanle=true,panlePos=ccp(10,540+i5_space),clickToNext=false,arrowDirect=1,arrowPos=ccp(320,450 + i5_space),showGirl=false,toStepId=27},
    -- 等待选择最大战力
    {stepId=27,clickRect=CCRectMake(226,11,185,140),hasCloseBtn=true,hasPanle=true,panlePos=ccp(10,235+i5_space),clickToNext=false,arrowDirect=1,arrowPos=ccp(320,240),showGirl=false,toStepId=28},
    -- 等待点击进攻按钮
    {stepId=28,clickRect=CCRectMake(426,11,185,140),hasCloseBtn=true,hasPanle=true,panlePos=ccp(10,235+i5_space),clickToNext=false,arrowDirect=1,arrowPos=ccp(520,240),showGirl=false,toStepId=29},
   -- 第二关战斗
    {stepId=29,clickRect=nil,hasCloseBtn=false,hasPanle=false,panlePos=nil,clickToNext=false,arrowDirect=1,arrowPos=nil,toStepId=30},
    -- 第二关战斗结束面板
    {stepId=30,clickRect=CCRectMake(219,255+i5_space/2,200,100),hasCloseBtn=false,hasPanle=true,panlePos=ccp(10,580+i5_space),clickToNext=false,arrowDirect=1,arrowPos=ccp(320,430+i5_space),showBlockBg = false,showGirl=false,toStepId=31},
    --NPC对话
    {stepId=31,clickRect=CCRectMake(295,-13,130,130),hasCloseBtn=false,hasPanle=true,panlePos=ccp(10,350),clickToNext=true,arrowDirect=1,arrowPos=ccp(368,200),showBlockBg = false,toStepId=55},
    {stepId=32,clickRect=nil,hasCloseBtn=false,hasPanle=false,panlePos=ccp(10,400+i5_space),clickToNext=true,arrowDirect=1,arrowPos=nil,showGirl=true,toStepId=2},
    --end
}
