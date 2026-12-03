
--stepId=步骤ID ,clickRect=可点击区域,hasCloseBtn=是否有关闭按钮,hasPanle=是否有面板,panlePos=面板坐标,clickToNext=点击屏幕进入下一步？ arrowDirect=1:向下 2:向上 3:右上    delayTime 可以不配置，显示引导面板的延迟时间 showGirl=是否显示小秘书 arrowPos = nil 时不显示箭头 showBlockBg 是否显示黑色背景遮盖(true 不显示clip，显示黑色背景 nil 显示clip 不显示黑色背景  false 不显示clip 不显示黑色迷雾效果 )
-- girlId：人物形象图片id   girldPos：如果为1，则人物在右侧   bigBtn：大按钮图片id 
-- chapterId：显示章节动画 不支持其它配置
local mapWidth = 3000
local mapHeight = 2048
newGuidCfg={
    --npc对话
    {stepId=1,clickRect=nil,hasCloseBtn=true,hasPanle=true,panlePos=ccp(0,G_SH/2-165),clickToNext=true,arrowDirect=1,arrowPos=nil,toStepId=2,girlId=1},
    --npc对话
    {stepId=2,hasCloseBtn=true,hasPanle=true,panlePos=ccp(0,G_SH/2-165),clickToNext=true,toStepId=3,girlId=2,girldPos=1},
    --npc对话
    {stepId=3,hasCloseBtn=true,hasPanle=true,panlePos=ccp(0,G_SH/2-165),clickToNext=true,toStepId=4,girlId=1},
    --npc对话
    {stepId=4,hasCloseBtn=true,hasPanle=true,panlePos=ccp(0,G_SH/2-165),clickToNext=false,toStepId=5,girlId=2,girldPos=1,bigBtn=2,bigBtnText="newGuide3_btnName_3"},
    --章节动画
    {stepId=5,chapterId=2,actionType=2,toStepId=6},
    --npc对话
    {stepId=6,hasCloseBtn=true,hasPanle=true,panlePos=ccp(0,G_SH/2-165),clickToNext=true,toStepId=7,girlId=1},
    --npc对话
    {stepId=7,hasCloseBtn=true,hasPanle=true,panlePos=ccp(0,G_SH/2-165),clickToNext=true,toStepId=8,girlId=2,girldPos=1},
    --npc对话
    {stepId=8,hasCloseBtn=true,hasPanle=true,panlePos=ccp(0,G_SH/2-165),clickToNext=true,toStepId=9,girlId=1},
    --点击章节任务按钮
    {stepId=9,clickRect=CCRectMake(-20,175,120,120),hasCloseBtn=true,hasPanle=true,panlePos=ccp(0,400),clickToNext=false,arrowDirect=4,arrowPos=ccp(250,240),toStepId=10},
    -- 出现引导员对话框，之后指引序号25向32合成
    {stepId=10,move=true,cellTb={25,32},toStepId=11},
    -- 出现引导员对话框，之后指引序号25向32合成
    {stepId=11,move=true,cellTb={32,31},toStepId=12},
    -- 出现引导员对话框，之后指引序号31向18合成
    {stepId=12,move=true,cellTb={31,18},toStepId=13},
    -- 出现引导员对话框，之后指引点击序号18上物品，产出物品p501到序号25上
    {stepId=13,clkCellTb={18,"p501", 25},hasCloseBtn=true,hasPanle=true,panlePos=ccp(0,0),clickToNext=false,arrowDirect=4,toStepId=14},
    -- 出现引导员对话框，之后指引点击序号18上物品，产出物品p901到序号32上
    {stepId=14,clkCellTb={18,"p901", 32},hasCloseBtn=true,hasPanle=true,panlePos=ccp(0,0),clickToNext=false,arrowDirect=4,toStepId=15},
    -- 出现引导员对话框，之后指引序号32向39合成
    {stepId=15,move=true,cellTb={32,39},toStepId=16},
    -- 出现引导员对话框，之后指引序号39向26合成
    {stepId=16,move=true,cellTb={39,26},toStepId=17},
    -- 出现引导员对话框，之后指引界面关闭按钮
    {stepId=17,clickRect=CCRectMake(G_SW-120,G_SH-80,150,120),hasCloseBtn=true,hasPanle=true,panlePos=ccp(0,0),clickToNext=false,arrowDirect=2,arrowPos=ccp(G_SW-55,G_SH-235),toStepId=18},
    -- 界面移动到造船厂位置，打开“重建造船厂”弹框
    {stepId=18,clickRect=CCRectMake(G_SW/2-90,G_SH/2-80,180,180),hasCloseBtn=true,hasPanle=true,panlePos=ccp(0,0),clickToNext=false,arrowDirect=1,arrowPos=ccp(G_SW/2,G_SH/2+200),portFocus=ccp(-1250, -(2048-1173)),toStepId=19},
    -- 指引“重建”按钮
    {stepId=19,clickRect=CCRectMake(G_SW/2-90,G_SH/2-320,180,180),hasCloseBtn=true,hasPanle=false,panlePos=ccp(0,0),clickToNext=false,arrowDirect=1,arrowPos=ccp(G_SW/2,G_SH/2+200),toStepId=31},
    {stepId=20},
    {stepId=21},
    {stepId=22},
    {stepId=23},
    {stepId=24},
    {stepId=25},
    {stepId=26},
    {stepId=27},
    {stepId=28},
    {stepId=29},
    {stepId=30},
     -- 回到主界面，出现引导员对话框，之后指引点击造船厂建筑
    {stepId=31,clickRect=CCRectMake(G_SW/2-90,G_SH/2-80,180,180),hasCloseBtn=false,hasPanle=true,panlePos=ccp(0,0),clickToNext=false,arrowDirect=1,arrowPos=ccp(G_SW/2,G_SH/2+200),portFocus=ccp(-1250, -(2048-1173)),toStepId=33},
    {stepId=32},
    --点击生产
    {stepId=33,clickRect=CCRectMake(G_VisibleSizeWidth-220,-15,120,120),hasCloseBtn=true,hasPanle=true,panlePos=ccp(0,350),clickToNext=false,arrowDirect=1,arrowPos=ccp(G_VisibleSizeWidth-160,225),toStepId=34},
    --点击加速
    {stepId=34,clickRect=CCRectMake(G_VisibleSizeWidth-140,G_VisibleSizeHeight-310,100,100),hasCloseBtn=true,hasPanle=true,panlePos=ccp(0,0),clickToNext=false,arrowDirect=2,arrowPos=ccp(G_VisibleSizeWidth-90,G_VisibleSizeHeight-450),toStepId=35},
    --点击关闭
    {stepId=35,clickRect=CCRectMake(G_VisibleSizeWidth-132,G_VisibleSizeHeight-102,150,120),hasCloseBtn=true,hasPanle=true,panlePos=ccp(0,0),clickToNext=false,arrowDirect=2,arrowPos=ccp(G_VisibleSizeWidth-55,G_VisibleSizeHeight-235),toStepId=36},
    --npc对话
    {stepId=36,hasCloseBtn=true,hasPanle=true,panlePos=ccp(0,G_SH/2-165),clickToNext=true,toStepId=37,girlId=1},
    --npc对话
    {stepId=37,hasCloseBtn=true,hasPanle=true,panlePos=ccp(0,G_SH/2-165),clickToNext=true,toStepId=38,girlId=2,girldPos=1},
    --npc对话
    {stepId=38,hasCloseBtn=true,hasPanle=true,panlePos=ccp(0,G_SH/2-165),clickToNext=true,toStepId=39,girlId=1},
    --点击章节任务按钮
    {stepId=39,clickRect=CCRectMake(-20,175,120,120),hasCloseBtn=true,hasPanle=false,panlePos=ccp(0,400),clickToNext=false,arrowDirect=4,arrowPos=ccp(250,240),toStepId=40},

     -- 打开合成工厂界面，下方出现“任务”功能图标，出现引导员对话框，之后指引点击“任务”图标
    {stepId=40,clickRect=CCRectMake(20,-20,150,150),hasCloseBtn=true,hasPanle=true,panlePos=ccp(0,400),clickToNext=false,arrowDirect=1,arrowPos=ccp(90,240),toStepId=41},
    -- 打开任务界面，出现引导员对话框，之后指引关闭按钮
    {stepId=41,clickRect=CCRectMake(G_SW-115,G_SH-(G_SH-620)*0.5-70,100,100),hasCloseBtn=true,hasPanle=true,panlePos=ccp(0,0),clickToNext=false,arrowDirect=2,arrowPos=ccp(G_SW-80,G_SH-(G_SH-620)*0.5-260),toStepId=42},

    -- 出现引导员对话框，之后指引序号24向17合成
    {stepId=42,move=true,cellTb={24,17},toStepId=43},
    -- 指引序号17向19合成
    {stepId=43,move=true,cellTb={17,19},toStepId=44},
    -- 指引序号19向33合成
    {stepId=44,move=true,cellTb={19,33},toStepId=45},
    -- 出现引导员对话框，之后指引点击序号33上物品，产出物品p1001到序号31上
    {stepId=45,clkCellTb={33, "p1001", 31},hasCloseBtn=true,hasPanle=true,panlePos=ccp(0,0),clickToNext=false,arrowDirect=4,toStepId=46},
    -- 出现引导员对话框，之后指引序号31向38合成
    {stepId=46,move=true,cellTb={31,38},toStepId=47},
    -- 指引序号38向40合成
    {stepId=47,move=true,cellTb={38,40},toStepId=48},
    -- 出现引导员对话框，之后指引点击“任务”图标
    {stepId=48,clickRect=CCRectMake(20,-20,150,150),hasCloseBtn=true,hasPanle=true,panlePos=ccp(0,400),clickToNext=false,arrowDirect=1,arrowPos=ccp(90,240),toStepId=49},
    -- 打开任务界面，指引点击“前往”
    {stepId=49,clickRect=CCRectMake(G_SW*0.5-75,(G_SH-620)*0.5-20,150,150),hasCloseBtn=true,hasPanle=false,panlePos=ccp(0,0),clickToNext=false,arrowDirect=1,arrowPos=ccp(G_SW*0.5,(G_SH-620)*0.5+220),toStepId=50},
    -- 关闭玩法界面，回到主界面，指引点击关卡上气泡图标
    {stepId=50,clickRect=CCRectMake(110,-15,130,130),hasCloseBtn=true,hasPanle=true,panlePos=ccp(0,400),clickToNext=false,arrowDirect=1,arrowPos=ccp(176,250),toStepId=51,girlId=1,girldPos=1},
    -- 打开第一章关卡界面，并弹出任务弹框，出现引导员对话框，之后指引“修复”按钮
    -- 点击“修复”，关闭弹窗，第一章关卡界面展现由第1关岛屿出现，再出现箭头，再按顺序出现后续关卡，且屏幕从左往右移动至第16关出现，在快速回到第1关所在在位置
    {stepId=51,clickRect=CCRectMake(G_SW/2-90,G_SH/2-320,180,180),hasCloseBtn=true,hasPanle=false,panlePos=ccp(0,0),clickToNext=false,arrowDirect=1,arrowPos=ccp(G_SW/2,G_SH/2+200),toStepId=52},
    --点击关卡海岛
    {stepId=52,clickRect=CCRectMake(110,145+(G_isIphoneX()==true and 150 or 0),160,160),hasCloseBtn=true,hasPanle=true,panlePos=ccp(0,400),clickToNext=false,arrowDirect=1,arrowPos=ccp(190,430+(G_isIphoneX()==true and 150 or 0)),toStepId=53},
    --空白，此时正在播放战斗动画
    {stepId=53,clickRect=nil,hasCloseBtn=true,hasPanle=false,panlePos=nil,clickToNext=false,arrowDirect=1,arrowPos=nil,toStepId=54},
    --点击战斗结算关闭按钮
    {stepId=54,clickRect=CCRectMake(G_VisibleSizeWidth/2-60,G_VisibleSizeHeight/2-345,120,120),hasCloseBtn=true,hasPanle=false,panlePos=ccp(10,640),clickToNext=false,arrowDirect=1,arrowPos=ccp(G_VisibleSizeWidth/2,G_VisibleSizeHeight/2-120),toStepId=55},
    --npc对话
    {stepId=55,hasCloseBtn=true,hasPanle=true,panlePos=ccp(0,0),clickToNext=true,toStepId=56,girlId=1},
    --点击章节任务按钮
    {stepId=56,clickRect=CCRectMake(-20,175,120,120),hasCloseBtn=true,hasPanle=true,panlePos=ccp(0,400),clickToNext=false,arrowDirect=4,arrowPos=ccp(250,240),toStepId=57},
    --指引点击“任务”图标
    {stepId=57,clickRect=CCRectMake(20,-20,150,150),hasCloseBtn=true,hasPanle=true,panlePos=ccp(0,400),clickToNext=false,arrowDirect=1,arrowPos=ccp(90,240),toStepId=58},
    --指引“任务”tab页签
    {stepId=58,clickRect=CCRectMake(G_SW*0.5+60,G_SH-(G_SH-620)*0.5-160,150,150),hasCloseBtn=true,hasPanle=true,panlePos=ccp(0,0),clickToNext=false,arrowDirect=2,arrowPos=ccp(G_SW*0.5+120,G_SH-(G_SH-620)*0.5-320),toStepId=59},
    -- 打开任务界面，指引点击“前往”
    {stepId=59,clickRect=CCRectMake(G_SW-200,(G_SH-620)*0.5+200,150,150),hasCloseBtn=true,hasPanle=false,panlePos=ccp(0,0),clickToNext=false,arrowDirect=2,arrowPos=ccp(G_SW-120,(G_SH-620)*0.5+30),toStepId=60},
    -- 打开主基地
    {stepId=60,clickRect=CCRectMake(G_SW/2-120,G_SH-350,180,180),hasCloseBtn=false,hasPanle=false,panlePos=ccp(0,0),clickToNext=false,arrowDirect=2,arrowPos=ccp(G_SW/2,G_SH-500),portFocus=ccp(-731.5, -1582),toStepId=61},
    -- 持续指引“快速升级”，直到升到{x}级
    {stepId=61,clickRect=CCRectMake(G_SW*0.25-70,-20,150,150),hasCloseBtn=true,hasPanle=true,panlePos=ccp(0,360),clickToNext=false,arrowDirect=1,arrowPos=ccp(G_SW*0.25,350),toStepId=62},
    -- 指引“关闭”按钮，并显示引导员对话框“建筑的升级需要等待一定时间，让我们先去交付任务吧！”
    {stepId=62,clickRect=CCRectMake(G_VisibleSizeWidth-132,G_VisibleSizeHeight-102,150,120),hasCloseBtn=true,hasPanle=true,panlePos=ccp(0,0),clickToNext=false,arrowDirect=2,arrowPos=ccp(G_VisibleSizeWidth-55,G_VisibleSizeHeight-235),toStepId=63},
    -- 点击章节任务按钮
    {stepId=63,clickRect=CCRectMake(-20,175,120,120),hasCloseBtn=true,hasPanle=false,panlePos=ccp(0,400),clickToNext=false,arrowDirect=4,arrowPos=ccp(250,240),toStepId=64},
    -- 打开合成界面，指引“任务”图标
    {stepId=64,clickRect=CCRectMake(20,-20,150,150),hasCloseBtn=true,hasPanle=false,panlePos=ccp(0,400),clickToNext=false,arrowDirect=1,arrowPos=ccp(90,240),toStepId=65},
    -- 默认选中“任务”页签，指引{任务id}的“领取”按钮
    {stepId=65,clickRect=CCRectMake(G_SW-200,(G_SH-620)*0.5+336,150,150),hasCloseBtn=false,hasPanle=false,panlePos=ccp(0,0),clickToNext=false,arrowDirect=2,arrowPos=ccp(G_SW-120,(G_SH-620)*0.5+120),toStepId=66},
    -- 点击“领取”按钮，关闭任务弹框，播放雾气消散动画 
    {stepId=66,hasCloseBtn=true,hasPanle=true,panlePos=ccp(0,0),clickToNext=true,toStepId=67,girlId=1},


    -- 指引“宝箱栏”图标
    {stepId=67,clickRect=CCRectMake(G_SW-170,-20,150,150),hasCloseBtn=true,hasPanle=true,panlePos=ccp(0,400),clickToNext=false,arrowDirect=1,arrowPos=ccp(G_SW-100,240),toStepId=68},
    -- 选中该物品 clickRect代码里改写了
    -- {stepId=68,clickRect=CCRectMake(194,-20,150,150),hasCloseBtn=true,hasPanle=false,panlePos=ccp(0,400),clickToNext=false,arrowDirect=2,arrowPos=ccp(G_SW-100,240),toStepId=69},
    -- 指引点击落在格子中的物品
    {stepId=68,hideQuan=false,clkCellTb={17, "p1401", 19},clickRect=CCRectMake(G_SW-170,-20,150,150),hasCloseBtn=true,hasPanle=true,panlePos=ccp(0,0),clickToNext=false,arrowDirect=1,toStepId=69},
    -- 选中该物品 clickRect代码里改写了
    {stepId=69,clickRect=CCRectMake(G_SW-170,-20,150,150),hasCloseBtn=true,hasPanle=false,panlePos=ccp(0,400),clickToNext=false,arrowDirect=1,arrowPos=ccp(G_SW-100,240),toStepId=70},
    -- 指引并框出界面上方物品信息栏
    {stepId=70,showKuang=true,clickRect=CCRectMake(G_SW*0.5,G_SH-140,G_SW-20,140),hasCloseBtn=true,hasPanle=true,panlePos=ccp(0,400),clickToNext=true,arrowDirect=2,arrowPos=ccp(G_SW*0.5,G_SH-360),toStepId=71},
    -- 指引点击界面右上角物品相信信息“i”号
    {stepId=71,clickRect=CCRectMake(G_SW-100,G_SH-160,100,100),hasCloseBtn=true,hasPanle=true,panlePos=ccp(0,400),clickToNext=false,arrowDirect=2,arrowPos=ccp(G_SW-60,G_SH-320),toStepId=72},
    -- 关闭
    {stepId=72,clickRect=CCRectMake(G_SW-(G_SW-540)*0.5-83,G_SH-(G_SH-G_getLS(500, 680))*0.5-73,100,100),hasCloseBtn=true,hasPanle=true,panlePos=ccp(0,0),clickToNext=false,arrowDirect=1,arrowPos=ccp(G_SW-80,G_SH-120),toStepId=73},
    -- 
    {stepId=73,hasCloseBtn=true,hasPanle=true,panlePos=ccp(0,0),clickToNext=true,girlId=1,toStepId=74},
    --结束
    {stepId=74},

}
