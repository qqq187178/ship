
--stepId=步骤ID ,clickRect=可点击区域,hasCloseBtn=是否有关闭按钮,hasPanle=是否有面板,panlePos=面板坐标,clickToNext=点击屏幕进入下一步？ arrowDirect=1:向下 2:向上 3:右上    delayTime 可以不配置，显示引导面板的延迟时间 showGirl=是否显示小秘书 arrowPos = nil 时不显示箭头 showBlockBg 是否显示黑色背景遮盖(true 不显示clip，显示黑色背景 nil 显示clip 不显示黑色背景  false 不显示clip 不显示黑色迷雾效果 )
-- girlId：人物形象图片id   girldPos：如果为1，则人物在右侧   bigBtn：大按钮图片id 
-- chapterId：显示章节动画 不支持其它配置
local mapWidth = 3000
local mapHeight = 2048
local space1250 = G_VisibleSizeHeight == 1250 and 114 or 0
newGuidCfg={
    --npc对话
    {stepId=1,clickRect=nil,hasCloseBtn=true,hasPanle=true,panlePos=ccp(0,G_VisibleSizeHeight/2-165),clickToNext=true,arrowDirect=1,arrowPos=nil,toStepId=2,girlId=1},
    --npc对话
    {stepId=2,hasCloseBtn=true,hasPanle=true,panlePos=ccp(0,G_VisibleSizeHeight/2-165),clickToNext=true,toStepId=3,girlId=2,girldPos=1},
    --npc对话
    {stepId=3,hasCloseBtn=true,hasPanle=true,panlePos=ccp(0,G_VisibleSizeHeight/2-165),clickToNext=true,toStepId=4,girlId=1},
    --npc对话
    {stepId=4,hasCloseBtn=true,hasPanle=true,panlePos=ccp(0,G_VisibleSizeHeight/2-165),clickToNext=false,toStepId=5,girlId=2,girldPos=1,bigBtn=2,bigBtnText="newGuide3_btnName_3"},
    --章节动画
    {stepId=5,chapterId=2,actionType=2,toStepId=6},
    --npc对话
    {stepId=6,hasCloseBtn=true,hasPanle=true,panlePos=ccp(0,G_VisibleSizeHeight/2-165),clickToNext=true,portFocus=ccp(-2210.5,-1197),toStepId=7,girlId=1},
    --点击轰炸按钮
    {stepId=7,hasCloseBtn=true,hasPanle=true,panlePos=ccp(0,0),clickToNext=false,toStepId=8,girlId=2,girldPos=1,bigBtn=1,bigBtnText="newGuide3_btnName_4"},
    --npc对话
    {stepId=8,hasCloseBtn=true,hasPanle=true,panlePos=ccp(0,0),clickToNext=true,toStepId=9,girlId=1},
    --点击资源建筑地块
    {stepId=9,clickRect=CCRectMake(G_VisibleSizeWidth/2+60,G_VisibleSizeHeight/2-115,150,130),hasCloseBtn=true,hasPanle=true,panlePos=ccp(0,0),clickToNext=false,arrowDirect=2,arrowPos=ccp(G_VisibleSizeWidth/2,G_VisibleSizeHeight/2-150),portFocus=ccp(-2210.5,-1197),toStepId=10},
    --点击建造铁矿
    {stepId=10,clickRect=CCRectMake(G_VisibleSizeWidth/2-60,G_VisibleSizeHeight-780,120,120),hasCloseBtn=true,hasPanle=true,panlePos=ccp(0,0),clickToNext=false,arrowDirect=1,arrowPos=ccp(G_VisibleSizeWidth/2,G_VisibleSizeHeight-500),toStepId=11},
    --npc对话
    {stepId=11,hasCloseBtn=true,hasPanle=true,panlePos=ccp(0,0),clickToNext=true,toStepId=12},
    --点击造船厂
    {stepId=12,clickRect=CCRectMake(G_VisibleSizeWidth/2-90,G_VisibleSizeHeight/2-80,180,180),hasCloseBtn=true,hasPanle=true,panlePos=ccp(0,0),clickToNext=false,arrowDirect=1,arrowPos=ccp(G_VisibleSizeWidth/2,G_VisibleSizeHeight/2+200),portFocus=ccp(-1250, -(2048-1173)),toStepId=13},
    --点击生产
    {stepId=13,clickRect=CCRectMake(G_VisibleSizeWidth-220,-15,120,120),hasCloseBtn=true,hasPanle=true,panlePos=ccp(0,350),clickToNext=false,arrowDirect=1,arrowPos=ccp(G_VisibleSizeWidth-160,225),toStepId=14},
    --点击加速
    {stepId=14,clickRect=CCRectMake(G_VisibleSizeWidth-140,G_VisibleSizeHeight-310,100,100),hasCloseBtn=true,hasPanle=true,panlePos=ccp(0,0),clickToNext=false,arrowDirect=2,arrowPos=ccp(G_VisibleSizeWidth-90,G_VisibleSizeHeight-450),toStepId=15},
    --点击关闭
    {stepId=15,clickRect=CCRectMake(G_VisibleSizeWidth-132,G_VisibleSizeHeight-102,150,120),hasCloseBtn=true,hasPanle=true,panlePos=ccp(0,0),clickToNext=false,arrowDirect=2,arrowPos=ccp(G_VisibleSizeWidth-55,G_VisibleSizeHeight-235),toStepId=16},
    --npc对话
    {stepId=16,hasCloseBtn=true,hasPanle=true,panlePos=ccp(0,400),clickToNext=true,toStepId=17},
    --点击关卡
    {stepId=17,clickRect=CCRectMake(110,-15,130,130),hasCloseBtn=true,hasPanle=true,panlePos=ccp(0,400),clickToNext=false,arrowDirect=1,arrowPos=ccp(176,250),toStepId=18,girlId=2,girldPos=1},
    --点击关卡章节
    {stepId=18,clickRect=CCRectMake(G_VisibleSizeWidth/2-100,G_VisibleSizeHeight-720,200,200),hasCloseBtn=false,hasPanle=false,panlePos=ccp(0,0),clickToNext=false,arrowDirect=1,arrowPos=ccp(G_VisibleSizeWidth/2,G_VisibleSizeHeight-400),toStepId=19},
    --点击关卡海岛
    {stepId=19,clickRect=CCRectMake(110,145+(G_isIphoneX()==true and 150 or 0),160,160),hasCloseBtn=false,hasPanle=false,panlePos=ccp(0,0),clickToNext=false,arrowDirect=1,arrowPos=ccp(190,430+(G_isIphoneX()==true and 150 or 0)),toStepId=20},
    --空白，此时正在播放战斗动画
    {stepId=20,clickRect=nil,hasCloseBtn=false,hasPanle=false,panlePos=nil,clickToNext=false,arrowDirect=1,arrowPos=nil,toStepId=21},
    --点击战斗结算关闭按钮
    {stepId=21,clickRect=CCRectMake(G_VisibleSizeWidth/2-60,G_VisibleSizeHeight/2-345,120,120),hasCloseBtn=false,hasPanle=false,panlePos=ccp(10,640),clickToNext=false,arrowDirect=1,arrowPos=ccp(G_VisibleSizeWidth/2,G_VisibleSizeHeight/2-120),toStepId=22},
    --npc对话
    {stepId=22,hasCloseBtn=true,hasPanle=true,panlePos=ccp(0,0),clickToNext=true,toStepId=23,girlId=1},
    --点击章节任务按钮
    {stepId=23,clickRect=CCRectMake(-20,175,120,120),hasCloseBtn=true,hasPanle=true,panlePos=ccp(0,400),clickToNext=false,arrowDirect=4,arrowPos=ccp(250,240),toStepId=24},
    --结束
    {stepId=24},
}
