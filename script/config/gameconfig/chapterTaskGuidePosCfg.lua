ix_space=0--通用的x，pad适配用偏移量
techPad_space=0--科技面板的指引步骤，pad专用的偏移量
if G_isIphoneX() == true then
    ix_space=-60
end
if G_is5x(1, 0)==0 then
    ix_space=90
    techPad_space=20
end

chapterTaskGuidePosCfg=
{

towerMissionDialog={
    --潜艇巡逻版本新手指引
    {
        {stepId=1,flickerPos=ccp(G_SW/2,G_SH-G_is5x(795,745)-G_getLS(100,0)),toStepId=2},
        {stepId=2,flickerPos=ccp(G_SW/2-50,320),toStepId=3},
        {stepId=3,flickerPos=ccp(9999,9999),lastTime=5000,noSallowArea=CCRectMake(0,0,G_SW,G_SH),toStepId=3},
        {stepId=4,flickerPos=ccp(250,160),toStepId=0},
    }
},

specialTask={--2,5,8章奖励领取后，进行特殊引导的配置
    --2章结束解锁防御塔
    {
        {stepId=1,flickerPos=ccp(410,G_SH-360),toStepId=2,delay=0.8},
        {stepId=2,flickerPos=ccp(250,G_SH-647+ix_space),toStepId=3},
        {stepId=3,flickerPos=ccp(320,G_SH-880+ix_space),toStepId=4},--,panelPos=ccp(G_SW/2,G_SH-1020+ix_space)
        {stepId=4,flickerPos=ccp(320,G_SH-880+ix_space),toStepId=0,havePanel=true},
    },
    --5章结束解锁建筑位
    {
        {stepId=1,flickerPos=ccp(395,G_SH-105),toStepId=2},
        {stepId=2,flickerPos=ccp(530,G_SH-200),toStepId=3},
        {stepId=3,flickerPos=ccp(580,G_SH-50),toStepId=4},
        {stepId=4,flickerPos=ccp(40,G_SH-580),toStepId=5},
        {stepId=5,flickerPos=ccp(190,G_SH-705+ix_space),toStepId=6,havePanel=true,panelPos=ccp(G_SW/2,G_SH/2-350)},
        {stepId=6,flickerPos=ccp(320,G_SH-705+ix_space),toStepId=0},
    },
    --8章结束使用皮肤
    {
        {stepId=1,flickerPos=ccp(480,G_SH-450),toStepId=2},
        {stepId=2,flickerPos=ccp(245,G_SH-670),toStepId=3},
        {stepId=3,flickerPos=ccp(540,60),toStepId=4},
        {stepId=4,flickerPos=ccp(165,G_SH-705+ix_space),toStepId=0},
    },
},


chapterTaskDialog={--打开章节任务界面后进行的引导
    --引导点击任务的领取/前往按钮
    {
        {stepId=1,flickerPos=ccp(G_SW-100,G_SH-560),toStepId=0,delay=0.8},
    },
    --引导领取章节任务总奖励
    {
        {stepId=1,flickerPos=ccp(G_SW-68,G_SH-80-294+20+37+15),toStepId=0,delay=0.8},
    },
},

storyMapDialog={--关卡界面的对话文本
    {--第一章
        {stepId=1,flickerPos=ccp(9999,9999),lastTime=5000,noSallowArea=CCRectMake(0,0,G_SW,G_SH),havePanel=true,panelPos=ccp(G_SW/2,G_SH-350),toStepId=0},
        {stepId=2,flickerPos=ccp(9999,9999),lastTime=5000,noSallowArea=CCRectMake(0,0,G_SW,G_SH),havePanel=true,panelPos=ccp(G_SW/2,G_SH-350),toStepId=0},
        {stepId=3,flickerPos=ccp(9999,9999),lastTime=5000,noSallowArea=CCRectMake(0,0,G_SW,G_SH),havePanel=true,panelPos=ccp(G_SW/2,G_SH-350),toStepId=0},
        {stepId=4,flickerPos=ccp(9999,9999),lastTime=5000,noSallowArea=CCRectMake(0,0,G_SW,G_SH),havePanel=true,panelPos=ccp(G_SW/2,100),toStepId=0},
        {stepId=5,flickerPos=ccp(9999,9999),lastTime=5000,noSallowArea=CCRectMake(0,0,G_SW,G_SH),havePanel=true,panelPos=ccp(G_SW/2,100),toStepId=0},
        {stepId=6,flickerPos=ccp(9999,9999),lastTime=5000,noSallowArea=CCRectMake(0,0,G_SW,G_SH),havePanel=true,panelPos=ccp(G_SW/2,G_SH-350),toStepId=0},
        {stepId=7,flickerPos=ccp(9999,9999),lastTime=5000,noSallowArea=CCRectMake(0,0,G_SW,G_SH),havePanel=true,panelPos=ccp(G_SW/2,G_SH-350),toStepId=0},
        {stepId=8,flickerPos=ccp(9999,9999),lastTime=5000,noSallowArea=CCRectMake(0,0,G_SW,G_SH),havePanel=true,panelPos=ccp(G_SW/2,G_SH-350),toStepId=0},
        {stepId=9,flickerPos=ccp(9999,9999),lastTime=5000,noSallowArea=CCRectMake(0,0,G_SW,G_SH),havePanel=true,panelPos=ccp(G_SW/2,G_SH-350),toStepId=0},
        {stepId=10,flickerPos=ccp(9999,9999),lastTime=5000,noSallowArea=CCRectMake(0,0,G_SW,G_SH),havePanel=true,panelPos=ccp(G_SW/2,100),toStepId=0},
        {stepId=11,flickerPos=ccp(9999,9999),lastTime=5000,noSallowArea=CCRectMake(0,0,G_SW,G_SH),havePanel=true,panelPos=ccp(G_SW/2,100),toStepId=0},
        {stepId=12,flickerPos=ccp(9999,9999),lastTime=5000,noSallowArea=CCRectMake(0,0,G_SW,G_SH),havePanel=true,panelPos=ccp(G_SW/2,G_SH-350),toStepId=0},
        {stepId=13,flickerPos=ccp(9999,9999),lastTime=5000,noSallowArea=CCRectMake(0,0,G_SW,G_SH),havePanel=true,panelPos=ccp(G_SW/2,G_SH-350),toStepId=0},
        {stepId=14,flickerPos=ccp(9999,9999),lastTime=5000,noSallowArea=CCRectMake(0,0,G_SW,G_SH),havePanel=true,panelPos=ccp(G_SW/2,100),toStepId=0},
        {stepId=15,flickerPos=ccp(9999,9999),lastTime=5000,noSallowArea=CCRectMake(0,0,G_SW,G_SH),havePanel=true,panelPos=ccp(G_SW/2,100),toStepId=0},
        {stepId=16,flickerPos=ccp(9999,9999),lastTime=5000,noSallowArea=CCRectMake(0,0,G_SW,G_SH),havePanel=true,panelPos=ccp(G_SW/2,G_SH-350),toStepId=0},
    },
},

otherStep={--一些其他的特殊处理
    --第一章的升级主基地，后续关闭面板-指引到关卡
    {
        {stepId=1,flickerPos=ccp(500,50),toStepId=1},
        {},
        {},
        {stepId=4,flickerPos=ccp(500,50),toStepId=5},
        {stepId=5,flickerPos=ccp(G_SW-50,G_SH-50),toStepId=6},
        {stepId=6,flickerPos=ccp(180,50),toStepId=7},
        {stepId=7,flickerPos=ccp(G_SW/2,G_SH-620),noSallowArea=CCRectMake(0,G_SH-730,G_SW,200),toStepId=0},
    },
    --出征界面指引
    {
        {stepId=1,flickerPos=ccp(535,35),toStepId=17},
        {stepId=2,flickerPos=ccp(535,35),toStepId=17},
        {stepId=3,flickerPos=ccp(535,35),toStepId=17},
        {stepId=4,flickerPos=ccp(535,35),toStepId=17},
        {stepId=5,flickerPos=ccp(395,35),toStepId=16},
        {stepId=6,flickerPos=ccp(395,35),toStepId=16},
        {stepId=7,flickerPos=ccp(160,G_SH-350),toStepId=23},
        {stepId=8,flickerPos=ccp(395,35),toStepId=16},
        {stepId=9,flickerPos=ccp(395,35),toStepId=16},
        {},
        {},
        {},
        {},
        {},
        {},
        {stepId=16,flickerPos=ccp(535,35),toStepId=17},
        {stepId=17,flickerPos=ccp(9999,9999),lastTime=5000,noSallowArea=CCRectMake(0,0,G_SW,G_SH),toStepId=17},
        {stepId=18,flickerPos=ccp(G_SW/2+155,G_SH/2-285),toStepId=0},
        {stepId=19,flickerPos=ccp(395,G_SH/2+160),toStepId=20},
        {stepId=20,flickerPos=ccp(140,G_SH-310),toStepId=21},
        {stepId=21,flickerPos=ccp(G_SW/2,200),toStepId=16},
        {stepId=22,flickerPos=ccp(G_SW/2+205,G_SH/2-330),toStepId=0},
        {stepId=23,flickerPos=ccp(160,G_SH-350),toStepId=20},
    },
    --第4关结束，指引点击关闭按钮以及前往章节任务
    {
        {stepId=1,flickerPos=ccp(G_SW-50,G_SH-50),havePanel=true,toStepId=2},
        {stepId=2,flickerPos=ccp(G_SW-50,G_SH-50),toStepId=3},
        {stepId=3,flickerPos=ccp(40,240),toStepId=0},
    },
    --主基地4级升级到5级时，关闭基地界面后引导玩家创建角色
    {
        {stepId=1,flickerPos=ccp(50,G_SH-50),toStepId=2},
        {stepId=2,flickerPos=ccp(9999,9999),toStepId=2},
    },
    --第6关结束，指引领取奖励
    {
        {stepId=1,flickerPos=ccp(50,70),toStepId=2},
        {stepId=2,flickerPos=ccp(9999,9999),lastTime=5000,noSallowArea=CCRectMake(0,0,G_SW,G_SH),havePanel=true,panelPos=ccp(G_SW/2,G_SH-350),toStepId=0},
    },
    --第9关结束，指引点击关闭按钮以及前往章节任务
    {
        {stepId=1,flickerPos=ccp(G_SW-50,G_SH-50),havePanel=true,toStepId=2},
        {stepId=2,flickerPos=ccp(G_SW-50,G_SH-50),toStepId=3},
        {stepId=3,flickerPos=ccp(40,240),toStepId=0},
    },
},

--章节1
{
    --主基地达到X级
    {
        {stepId=1,flickerPos=ccp(165,50),toStepId=1},
        {},
        {},
        {stepId=4,flickerPos=ccp(500,50),toStepId=0}, 
    },
    --xx资源矿等级提升至x级
    {
        {stepId=1,flickerPos=ccp(570,G_SH-335),toStepId=2},
        {stepId=2,flickerPos=ccp(G_SW/2,G_SH-725),toStepId=0},
        {stepId=3,flickerPos=ccp(G_SW/2,G_SH/2),toStepId=5},
        {stepId=4,flickerPos=ccp(500,50),toStepId=0},
        {stepId=5,flickerPos=ccp(165,50),toStepId=5},
    },
    --指挥官等级达到x级
    {
        {type="jq38",index=3,picType=3,r={u={{r1=2000,index=1},{r2=2000,index=2},{r3=2000,index=3}}},num={3}},
    },
    --挑战关卡第X关并胜利
    {
        {stepId=1,flickerPos=ccp(G_SW/2,G_SH-260),toStepId=0,delay=0.6,noSallowArea=CCRectMake(0,G_SH-360,G_SW,200)}
    },
    --挑战塔防{难度}第{1}关并胜利（前端显示：若参数小于10000为{简单}，否则为{困难}；若参数大于10000，则减去10000后为第{1}关的参数）
    {
        {stepId=1,flickerPos=ccp(G_SW-95,G_SH-485),delay=1.1,toStepId=0}
    },
},
--章节2
{
    --主基地达到X级
    {
        {stepId=1,flickerPos=ccp(165,50),toStepId=1},
        {},
        {},
        {stepId=4,flickerPos=ccp(500,50),toStepId=0},
    },
    --任一造船厂达到X级
    {
        {stepId=1,flickerPos=ccp(165,50),toStepId=1},
        {},
        {},
        {stepId=4,flickerPos=ccp(500,50),toStepId=0},
    },
    --生产M艘N级战舰
    {
        {stepId=1,flickerPos=ccp(G_SW/2,G_SH-120),toStepId=2},
        {stepId=2,flickerPos=ccp(500,50),toStepId=0},
        {stepId=3,flickerPos=ccp(500,300),toStepId=2},
    },
    --挑战关卡第X关并胜利
    {
        {stepId=1,flickerPos=ccp(G_SW/2,G_SH-260),toStepId=0,delay=0.6,noSallowArea=CCRectMake(0,G_SH-360,G_SW,200)}
    },
    --挑战塔防{难度}第{1}关并胜利（前端显示：若参数小于10000为{简单}，否则为{困难}；若参数大于10000，则减去10000后为第{1}关的参数）
    {
        {stepId=1,flickerPos=ccp(G_SW-95,G_SH-485),delay=1.1,toStepId=0}
    },
},
--章节3
{
    --科技中心达到X级
    {
        {stepId=1,flickerPos=ccp(165,50),toStepId=1},
        {},
        {},
        {stepId=4,flickerPos=ccp(500,50),toStepId=0},
        {stepId=5,flickerPos=ccp(G_SW/2,50),toStepId=1},
    },
    --xx资源矿等级提升至x级
    {
        {stepId=1,flickerPos=ccp(570,G_SH-465),toStepId=2},
        {stepId=2,flickerPos=ccp(G_SW/2,G_SH-855),toStepId=3},
        {stepId=3,flickerPos=ccp(G_SW/2,G_SH/2),toStepId=5},
        {stepId=4,flickerPos=ccp(500,50),toStepId=0},
        {stepId=5,flickerPos=ccp(165,50),toStepId=5},
    },
    --声望等级达到X级
    {
        {type="jq28",index=3,picType=3,r={u={{r1=5000,index=1},{r2=5000,index=2},{r3=5000,index=3}}},num={3}},
    },
    --装备x个海兵方阵
    {
        {type="jq29",index=4,picType=3,r={u={{r1=5000,index=1},{r2=5000,index=2},{r3=5000,index=3}}},num={1}},
    },
    --挑战关卡第X关并胜利
    {
        {stepId=1,flickerPos=ccp(G_SW/2,G_SH-260),toStepId=0,delay=0.6,noSallowArea=CCRectMake(0,G_SH-360,G_SW,200)}
    },
},
--章节4
{
    --主基地达到X级
    {
        {stepId=1,flickerPos=ccp(165,50),toStepId=1},
        {},
        {},
        {stepId=4,flickerPos=ccp(500,50),toStepId=0},
    },
    --xx资源矿等级提升至x级
    {
        {stepId=1,flickerPos=ccp(570,G_SH-595),toStepId=2},
        {stepId=2,flickerPos=ccp(G_SW/2,G_SH-985),toStepId=3},
        {stepId=3,flickerPos=ccp(G_SW/2,G_SH/2),toStepId=5},
        {stepId=4,flickerPos=ccp(500,50),toStepId=0},
        {stepId=5,flickerPos=ccp(165,50),toStepId=5},
    },
    --xx科技等级提升至x级 type="jq36"
    {
        {stepId=1,flickerPos=ccp(500,G_SH-120),toStepId=2},
        {stepId=2,flickerPos=ccp(600,G_SH-227),toStepId=3},
        {stepId=3,flickerPos=ccp(120,G_SH-360+techPad_space),toStepId=4},
        {stepId=4,flickerPos=ccp(470,G_SH-865+ix_space),toStepId=nil}
    },
    --仓库达到X级
    {
        {stepId=1,flickerPos=ccp(165,50),toStepId=1},
        {},
        {},
        {stepId=4,flickerPos=ccp(500,50),toStepId=0},
        {stepId=5,flickerPos=ccp(G_SW/2,50),toStepId=1},
    },
    --挑战塔防{难度}第{1}关并胜利（前端显示：若参数小于10000为{简单}，否则为{困难}；若参数大于10000，则减去10000后为第{1}关的参数）
    {
        {stepId=1,flickerPos=ccp(G_SW-95,G_SH-485),delay=1.1,toStepId=0}
    },
},
--章节5
{
    --科技中心达到X级
    {
        {stepId=1,flickerPos=ccp(165,50),toStepId=1},
        {},
        {},
        {stepId=4,flickerPos=ccp(500,50),toStepId=0},
    },
    --任一造船厂达到X级
    {
        {stepId=1,flickerPos=ccp(165,50),toStepId=1},
        {},
        {},
        {stepId=4,flickerPos=ccp(500,50),toStepId=0},
    },
    --稀土工厂达到X级
    {
        {stepId=1,flickerPos=ccp(165,50),toStepId=1},
        {},
        {},
        {stepId=4,flickerPos=ccp(500,50),toStepId=0},
        {stepId=5,flickerPos=ccp(G_SW/2,50),toStepId=1},
    },
    --加入军团
    {type="jq11",index=4,picType=4,r={u={{r1=12000,index=1},{r2=12000,index=2},{r3=12000,index=3}}},num={1}},
    --挑战关卡第X关并胜利
    {
        {stepId=1,flickerPos=ccp(G_SW/2,G_SH-260),toStepId=0,delay=0.6,noSallowArea=CCRectMake(0,G_SH-360,G_SW,200)}
    },

},
--章节6
{
    --主基地达到X级
    {
        {stepId=1,flickerPos=ccp(165,50),toStepId=1},
        {},
        {},
        {stepId=4,flickerPos=ccp(500,50),toStepId=0},
    },
    --xx科技等级提升至x级
    {
        {stepId=1,flickerPos=ccp(500,G_SH-120),toStepId=3},
        {stepId=2,flickerPos=ccp(600,G_SH-227),toStepId=3},
        {stepId=3,flickerPos=ccp(120,G_SH-360+techPad_space),toStepId=4},
        {stepId=4,flickerPos=ccp(470,G_SH-865+ix_space),toStepId=0}
    },
    --拥有M个N级内矿建筑
    {
        {stepId=1,flickerPos=ccp(570,G_SH-335),toStepId=6},
        {stepId=2,flickerPos=ccp(570,G_SH-465),toStepId=7},
        {stepId=3,flickerPos=ccp(570,G_SH-595),toStepId=8},
        {stepId=4,flickerPos=ccp(500,50),toStepId=0},
        {stepId=5,flickerPos=ccp(165,50),toStepId=5},
        {stepId=6,flickerPos=ccp(G_SW/2,G_SH-725),toStepId=0},
        {stepId=7,flickerPos=ccp(G_SW/2,G_SH-855),toStepId=0},
        {stepId=8,flickerPos=ccp(G_SW/2,G_SH-985),toStepId=0},
    },
    --装置车间达到X级
    {
        {stepId=1,flickerPos=ccp(165,50),toStepId=1},
        {},
        {},
        {stepId=4,flickerPos=ccp(500,50),toStepId=0},
        {stepId=5,flickerPos=ccp(G_SW/2,50),toStepId=0},
    },
    --任意M个指挥官技能达到N级
    {
        {stepId=1,flickerPos=ccp(250,G_SH-110),toStepId=1},
        {stepId=2,flickerPos=ccp(85,G_SH-195),toStepId=2,noSallowArea=CCRectMake(0,G_SH-220,150,70)},
        {stepId=3,flickerPos=ccp(85,G_SH-270),toStepId=3,noSallowArea=CCRectMake(0,G_SH-290,150,70)},
        {stepId=4,flickerPos=ccp(85,G_SH-340),toStepId=4,noSallowArea=CCRectMake(0,G_SH-360,150,70)},
        {stepId=5,flickerPos=ccp(85,G_SH-410),toStepId=5,noSallowArea=CCRectMake(0,G_SH-430,150,70)},
        {stepId=6,flickerPos=ccp(85,G_SH-480),toStepId=6,noSallowArea=CCRectMake(0,G_SH-500,150,70)},
        {stepId=7,flickerPos=ccp(G_SW-80,G_SH-240),toStepId=7},
        {stepId=8,flickerPos=ccp(G_SW-80,G_SH-370),toStepId=8},
        {stepId=9,flickerPos=ccp(G_SW-80,G_SH-500),toStepId=9},
        {stepId=10,flickerPos=ccp(G_SW-80,G_SH-630),toStepId=10},
        {stepId=11,flickerPos=ccp(320,G_SH-125),toStepId=11},
    },
    --挑战塔防{难度}第{1}关并胜利（前端显示：若参数小于10000为{简单}，否则为{困难}；若参数大于10000，则减去10000后为第{1}关的参数）
    {
        {stepId=1,flickerPos=ccp(G_SW-95,G_SH-485),delay=1.1,toStepId=0}
    },
},
--章节7
{
    --科技中心达到X级
    {
        {stepId=1,flickerPos=ccp(165,50),toStepId=1},
        {},
        {},
        {stepId=4,flickerPos=ccp(500,50),toStepId=0},
    },
    --世界地图采集任意资源x次
    {
        {stepId=1,flickerPos=ccp(G_SW/2,G_SH/2),toStepId=0},
    },
    --统率等级达到X级
    {
        {stepId=1,flickerPos=ccp(250,G_SH-660),toStepId=2},
        {stepId=2,flickerPos=ccp(G_SW-195,G_SH/2-152),toStepId=2},
        {stepId=3,flickerPos=ccp(G_SW-100,G_SH-485),toStepId=2},
    },
    --攻打X次补给线胜利
    {
        {stepId=1,flickerPos=ccp(530,G_SH-200),toStepId=2},
        {stepId=2,flickerPos=ccp(G_SW-70,G_SH-345),toStepId=0},
    },
    --装配M个N级及以上的配件
    {
        {stepId=1,flickerPos=ccp(G_SW/2,G_SH/2+G_is5x(190,130)),delay=1.3,toStepId=15},
        {stepId=2,flickerPos=ccp(G_SW/8,G_SH-120),toStepId=2},
        {stepId=3,flickerPos=ccp(G_SW*3/8,G_SH-120),toStepId=3},
        {stepId=4,flickerPos=ccp(G_SW*5/8,G_SH-120),toStepId=4},
        {stepId=5,flickerPos=ccp(G_SW*7/8,G_SH-120),toStepId=5},
        {stepId=6,flickerPos=ccp(82, G_SH - 240 - G_is5x(20,10)),toStepId=14},
        {stepId=7,flickerPos=ccp(G_SW - 82, G_SH - 240 - G_is5x(20,10)),toStepId=14},
        {stepId=8,flickerPos=ccp(82, G_SH - 240 - G_is5x(20,10) - G_is5x(135,110)),toStepId=14},
        {stepId=9,flickerPos=ccp(G_SW - 82, G_SH - 240 - G_is5x(20,10) - G_is5x(135,110)),toStepId=14},
        {stepId=10,flickerPos=ccp(82, G_SH - 240 - G_is5x(20,10) - G_is5x(135,110) * 2),toStepId=14},
        {stepId=11,flickerPos=ccp(G_SW - 82, G_SH - 240 - G_is5x(20,10) - G_is5x(135,110) * 2),toStepId=14},
        {stepId=12,flickerPos=ccp(82, G_SH - 240 - G_is5x(20,10) - G_is5x(135,110) * 3),toStepId=14},
        {stepId=13,flickerPos=ccp(G_SW - 82, G_SH - 240 - G_is5x(20,10) - G_is5x(135,110) * 3),toStepId=14},
        {stepId=14,flickerPos=ccp(G_SW/2-160,G_SH/2-190),toStepId=14},
        {stepId=15,flickerPos=ccp(99999,99999),toStepId=15,noSallowArea=CCRectMake(0,0,G_SW,G_SH)},
        {stepId=16,flickerPos=ccp(82, G_SH - 240 - G_is5x(20,10)),toStepId=24},
        {stepId=17,flickerPos=ccp(G_SW - 82, G_SH - 240 - G_is5x(20,10)),toStepId=24},
        {stepId=18,flickerPos=ccp(82, G_SH - 240 - G_is5x(20,10) - G_is5x(135,110)),toStepId=24},
        {stepId=19,flickerPos=ccp(G_SW - 82, G_SH - 240 - G_is5x(20,10) - G_is5x(135,110)),toStepId=24},
        {stepId=20,flickerPos=ccp(82, G_SH - 240 - G_is5x(20,10) - G_is5x(135,110) * 2),toStepId=24},
        {stepId=21,flickerPos=ccp(G_SW - 82, G_SH - 240 - G_is5x(20,10) - G_is5x(135,110) * 2),toStepId=24},
        {stepId=22,flickerPos=ccp(82, G_SH - 240 - G_is5x(20,10) - G_is5x(135,110) * 3),toStepId=24},
        {stepId=23,flickerPos=ccp(G_SW - 82, G_SH - 240 - G_is5x(20,10) - G_is5x(135,110) * 3),toStepId=24},
        {stepId=24,flickerPos=ccp(190, G_SH - G_is5x(210,175)),toStepId=25},
        {stepId=25,flickerPos=ccp(G_is5x(G_SW/2,G_SW/2-70), G_SH-G_is5x(955,790)),toStepId=25},
    },
    --挑战关卡第X关并胜利
    {
        {stepId=1,flickerPos=ccp(G_SW/2,G_SH-260),toStepId=0,delay=0.6,noSallowArea=CCRectMake(0,G_SH-360,G_SW,200)}
    },
},
--章节8
{
    --主基地达到X级
    {
        {stepId=1,flickerPos=ccp(165,50),toStepId=1},
        {},
        {},
        {stepId=4,flickerPos=ccp(500,50),toStepId=0},
    },
    --任一造船厂达到X级
    {
        {stepId=1,flickerPos=ccp(165,50),toStepId=1},
        {},
        {},
        {stepId=4,flickerPos=ccp(500,50),toStepId=0},
    },
    --拥有M个N级内矿建筑
    {
        {stepId=1,flickerPos=ccp(570,G_SH-335),toStepId=6},
        {stepId=2,flickerPos=ccp(570,G_SH-465),toStepId=7},
        {stepId=3,flickerPos=ccp(570,G_SH-595),toStepId=8},
        {stepId=4,flickerPos=ccp(500,50),toStepId=0},
        {stepId=5,flickerPos=ccp(165,50),toStepId=5},
        {stepId=6,flickerPos=ccp(G_SW/2,G_SH-725),toStepId=0},
        {stepId=7,flickerPos=ccp(G_SW/2,G_SH-855),toStepId=0},
        {stepId=8,flickerPos=ccp(G_SW/2,G_SH-985),toStepId=0},
    },
    --装备x个海兵方阵
    {
        {type="jq29",index=4,picType=3,r={u={{r1=35000,index=1},{r2=35000,index=2},{r3=35000,index=3},{gold=5000,index=4},{r4=5000,index=5}}},num={3}},
    },
    --指挥官等级达到x级
    {
        {type="jq38",index=5,picType=3,r={u={{r1=35000,index=1},{r2=35000,index=2},{r3=35000,index=3},{gold=5000,index=4},{r4=5000,index=5}}},num={11}},
    },
    --挑战塔防{难度}第{1}关并胜利（前端显示：若参数小于10000为{简单}，否则为{困难}；若参数大于10000，则减去10000后为第{1}关的参数）
    {
        {stepId=1,flickerPos=ccp(G_SW-95,G_SH-485),delay=1.1,toStepId=0}
    },
},
--章节9
{
    --科技中心达到X级
    {
        {stepId=1,flickerPos=ccp(165,50),toStepId=1},
        {},
        {},
        {stepId=4,flickerPos=ccp(500,50),toStepId=0},
        {stepId=5,flickerPos=ccp(G_SW/2,50),toStepId=1},
    },
    --xx科技等级提升至x级
    {
        {stepId=1,flickerPos=ccp(500,G_SH-120),toStepId=2},
        {stepId=2,flickerPos=ccp(600,G_SH-227),toStepId=3},
        {stepId=3,flickerPos=ccp(120,G_SH-560+techPad_space),toStepId=4},
        {stepId=4,flickerPos=ccp(470,G_SH-865+ix_space),toStepId=0}
    },
    --改船厂达到X级
    {
        {stepId=1,flickerPos=ccp(165,50),toStepId=1},
        {},
        {},
        {stepId=4,flickerPos=ccp(500,50),toStepId=0},
        {stepId=5,flickerPos=ccp(G_SW/2,50),toStepId=1},
    },
    --统率等级达到X级
    {
        {stepId=1,flickerPos=ccp(250,G_SH-660),toStepId=2},
        {stepId=2,flickerPos=ccp(G_SW-195,G_SH/2-152),toStepId=2},
        {stepId=3,flickerPos=ccp(G_SW-100,G_SH-485),toStepId=2},
    },
    --参加x场军事演习
    {
        {stepId=1,flickerPos=ccp(530,G_SH-200),toStepId=0},
    },
    --挑战关卡第X关并胜利
    {
        {stepId=1,flickerPos=ccp(G_SW/2,G_SH-260),toStepId=0,delay=0.6,noSallowArea=CCRectMake(0,G_SH-360,G_SW,200)}
    },

},
--章节10
{
    --主基地达到X级
    {
        {stepId=1,flickerPos=ccp(165,50),toStepId=1},
        {},
        {},
        {stepId=4,flickerPos=ccp(500,50),toStepId=0},
    },
    --任一造船厂达到X级
    {
        {stepId=1,flickerPos=ccp(165,50),toStepId=1},
        {},
        {},
        {stepId=4,flickerPos=ccp(500,50),toStepId=0},
    },
    --仓库达到X级
    {
        {stepId=1,flickerPos=ccp(165,50),toStepId=1},
        {},
        {},
        {stepId=4,flickerPos=ccp(500,50),toStepId=0},
        {stepId=5,flickerPos=ccp(G_SW/2,50),toStepId=1},
    },
    --任意M个指挥官技能达到N级
    {
        {stepId=1,flickerPos=ccp(250,G_SH-110),toStepId=1},
        {stepId=2,flickerPos=ccp(85,G_SH-195),toStepId=2,noSallowArea=CCRectMake(0,G_SH-220,150,70)},
        {stepId=3,flickerPos=ccp(85,G_SH-270),toStepId=3,noSallowArea=CCRectMake(0,G_SH-290,150,70)},
        {stepId=4,flickerPos=ccp(85,G_SH-340),toStepId=4,noSallowArea=CCRectMake(0,G_SH-360,150,70)},
        {stepId=5,flickerPos=ccp(85,G_SH-410),toStepId=5,noSallowArea=CCRectMake(0,G_SH-430,150,70)},
        {stepId=6,flickerPos=ccp(85,G_SH-480),toStepId=6,noSallowArea=CCRectMake(0,G_SH-500,150,70)},
        {stepId=7,flickerPos=ccp(G_SW-80,G_SH-240),toStepId=7},
        {stepId=8,flickerPos=ccp(G_SW-80,G_SH-370),toStepId=8},
        {stepId=9,flickerPos=ccp(G_SW-80,G_SH-500),toStepId=9},
        {stepId=10,flickerPos=ccp(G_SW-80,G_SH-630),toStepId=10},
        {stepId=11,flickerPos=ccp(320,G_SH-125),toStepId=11},
    },
    --装配M个N级及以上的配件
    {
        {stepId=1,flickerPos=ccp(G_SW/2,G_SH/2+G_is5x(190,130)),delay=1.3,toStepId=15},
        {stepId=2,flickerPos=ccp(G_SW/8,G_SH-120),toStepId=2},
        {stepId=3,flickerPos=ccp(G_SW*3/8,G_SH-120),toStepId=3},
        {stepId=4,flickerPos=ccp(G_SW*5/8,G_SH-120),toStepId=4},
        {stepId=5,flickerPos=ccp(G_SW*7/8,G_SH-120),toStepId=5},
        {stepId=6,flickerPos=ccp(82, G_SH - 240 - G_is5x(20,10)),toStepId=14},
        {stepId=7,flickerPos=ccp(G_SW - 82, G_SH - 240 - G_is5x(20,10)),toStepId=14},
        {stepId=8,flickerPos=ccp(82, G_SH - 240 - G_is5x(20,10) - G_is5x(135,110)),toStepId=14},
        {stepId=9,flickerPos=ccp(G_SW - 82, G_SH - 240 - G_is5x(20,10) - G_is5x(135,110)),toStepId=14},
        {stepId=10,flickerPos=ccp(82, G_SH - 240 - G_is5x(20,10) - G_is5x(135,110) * 2),toStepId=14},
        {stepId=11,flickerPos=ccp(G_SW - 82, G_SH - 240 - G_is5x(20,10) - G_is5x(135,110) * 2),toStepId=14},
        {stepId=12,flickerPos=ccp(82, G_SH - 240 - G_is5x(20,10) - G_is5x(135,110) * 3),toStepId=14},
        {stepId=13,flickerPos=ccp(G_SW - 82, G_SH - 240 - G_is5x(20,10) - G_is5x(135,110) * 3),toStepId=14},
        {stepId=14,flickerPos=ccp(G_SW/2-160,G_SH/2-190),toStepId=14},
        {stepId=15,flickerPos=ccp(99999,99999),toStepId=15,noSallowArea=CCRectMake(0,0,G_SW,G_SH)},
        {stepId=16,flickerPos=ccp(82, G_SH - 240 - G_is5x(20,10)),toStepId=24},
        {stepId=17,flickerPos=ccp(G_SW - 82, G_SH - 240 - G_is5x(20,10)),toStepId=24},
        {stepId=18,flickerPos=ccp(82, G_SH - 240 - G_is5x(20,10) - G_is5x(135,110)),toStepId=24},
        {stepId=19,flickerPos=ccp(G_SW - 82, G_SH - 240 - G_is5x(20,10) - G_is5x(135,110)),toStepId=24},
        {stepId=20,flickerPos=ccp(82, G_SH - 240 - G_is5x(20,10) - G_is5x(135,110) * 2),toStepId=24},
        {stepId=21,flickerPos=ccp(G_SW - 82, G_SH - 240 - G_is5x(20,10) - G_is5x(135,110) * 2),toStepId=24},
        {stepId=22,flickerPos=ccp(82, G_SH - 240 - G_is5x(20,10) - G_is5x(135,110) * 3),toStepId=24},
        {stepId=23,flickerPos=ccp(G_SW - 82, G_SH - 240 - G_is5x(20,10) - G_is5x(135,110) * 3),toStepId=24},
        {stepId=24,flickerPos=ccp(190, G_SH - G_is5x(210,175)),toStepId=25},
        {stepId=25,flickerPos=ccp(G_is5x(G_SW/2,G_SW/2-70), G_SH-G_is5x(955,790)),toStepId=25},
    },
    --挑战塔防{难度}第{1}关并胜利（前端显示：若参数小于10000为{简单}，否则为{困难}；若参数大于10000，则减去10000后为第{1}关的参数）
    {
        {stepId=1,flickerPos=ccp(G_SW-95,G_SH-485),delay=1.1,toStepId=0},
        {stepId=2,flickerPos=ccp(G_SW-85,G_SH-355),toStepId=1},
    },
},
--章节11
{
    --科技中心达到X级
    {
        {stepId=1,flickerPos=ccp(165,50),toStepId=1},
        {},
        {},
        {stepId=4,flickerPos=ccp(500,50),toStepId=0},
    },
    --任意M个科技达到N级
    {
        {stepId=1,flickerPos=ccp(500,G_SH-120),toStepId=1},
        {stepId=2,flickerPos=ccp(G_SW-124, G_SH-360-G_is5x(200, 160)*2),toStepId=11},
        {stepId=3,flickerPos=ccp(G_SW-124, G_SH-360-G_is5x(200, 160)),toStepId=11},
        {stepId=4,flickerPos=ccp(G_SW-124, G_SH-360),toStepId=11},
        {stepId=5,flickerPos=ccp(G_SW*0.5, G_is5x(G_SH-360-80, G_SH-360)-G_is5x(200, 160)*2),toStepId=11},
        {stepId=6,flickerPos=ccp(G_SW*0.5, G_is5x(G_SH-360-80, G_SH-360)-G_is5x(200, 160)),toStepId=11},
        {stepId=7,flickerPos=ccp(G_SW*0.5, G_is5x(G_SH-360-80, G_SH-360)),toStepId=11},
        {stepId=8,flickerPos=ccp(124, G_SH-360-G_is5x(200, 160)*2),toStepId=11},
        {stepId=9,flickerPos=ccp(124, G_SH-360-G_is5x(200, 160)),toStepId=11},
        {stepId=10,flickerPos=ccp(124,G_SH-360),toStepId=11},
        {stepId=11,flickerPos=ccp(470,G_SH-865+ix_space),toStepId=0}
    },
    --稀土工厂达到X级
    {
        {stepId=1,flickerPos=ccp(165,50),toStepId=1},
        {},
        {},
        {stepId=4,flickerPos=ccp(500,50),toStepId=0},
        {stepId=5,flickerPos=ccp(G_SW/2,50),toStepId=1},
    },
    --世界地图采集xx任意资源
    {
        {stepId=1,flickerPos=ccp(G_SW/2,G_SH/2),toStepId=0},
    },
    --拥有x个等级x的将领
    {
        {stepId=1,flickerPos=ccp(G_SW*0.5,G_SH-220),toStepId=2},
        {stepId=2,flickerPos=ccp(90,G_SH-310),toStepId=3},
        {stepId=3,flickerPos=ccp(G_SW*0.5,G_SH-470),toStepId=0},
    },
    --挑战关卡第X关并胜利
    {
        {stepId=1,flickerPos=ccp(G_SW/2,G_SH-260),toStepId=0,delay=0.6,noSallowArea=CCRectMake(0,G_SH-360,G_SW,200)}
    },
},
--章节12
{
    --主基地达到X级
    {
        {stepId=1,flickerPos=ccp(165,50),toStepId=1},
        {},
        {},
        {stepId=4,flickerPos=ccp(500,50),toStepId=0},
    },
    --任意M个科技达到N级
    {
        {stepId=1,flickerPos=ccp(500,G_SH-120),toStepId=1},
        {stepId=2,flickerPos=ccp(G_SW-124, G_SH-360-G_is5x(200, 160)*2),toStepId=11},
        {stepId=3,flickerPos=ccp(G_SW-124, G_SH-360-G_is5x(200, 160)),toStepId=11},
        {stepId=4,flickerPos=ccp(G_SW-124, G_SH-360),toStepId=11},
        {stepId=5,flickerPos=ccp(G_SW*0.5, G_is5x(G_SH-360-80, G_SH-360)-G_is5x(200, 160)*2),toStepId=11},
        {stepId=6,flickerPos=ccp(G_SW*0.5, G_is5x(G_SH-360-80, G_SH-360)-G_is5x(200, 160)),toStepId=11},
        {stepId=7,flickerPos=ccp(G_SW*0.5, G_is5x(G_SH-360-80, G_SH-360)),toStepId=11},
        {stepId=8,flickerPos=ccp(124, G_SH-360-G_is5x(200, 160)*2),toStepId=11},
        {stepId=9,flickerPos=ccp(124, G_SH-360-G_is5x(200, 160)),toStepId=11},
        {stepId=10,flickerPos=ccp(124,G_SH-360),toStepId=11},
        {stepId=11,flickerPos=ccp(470,G_SH-865+ix_space),toStepId=0}
    },
    --生产M艘N级战舰
    {
        {stepId=1,flickerPos=ccp(G_SW/2,G_SH-120),toStepId=2},
        {stepId=2,flickerPos=ccp(500,50),toStepId=0},
        {stepId=3,flickerPos=ccp(270,410),toStepId=2},
    },
    --改船厂达到X级
    {
        {stepId=1,flickerPos=ccp(165,50),toStepId=1},
        {},
        {},
        {stepId=4,flickerPos=ccp(500,50),toStepId=0},
        {stepId=5,flickerPos=ccp(G_SW/2,50),toStepId=1},
    },
    --任意M个指挥官技能达到N级
    {
        {stepId=1,flickerPos=ccp(250,G_SH-110),toStepId=1},
        {stepId=2,flickerPos=ccp(85,G_SH-195),toStepId=2,noSallowArea=CCRectMake(0,G_SH-220,150,70)},
        {stepId=3,flickerPos=ccp(85,G_SH-270),toStepId=3,noSallowArea=CCRectMake(0,G_SH-290,150,70)},
        {stepId=4,flickerPos=ccp(85,G_SH-340),toStepId=4,noSallowArea=CCRectMake(0,G_SH-360,150,70)},
        {stepId=5,flickerPos=ccp(85,G_SH-410),toStepId=5,noSallowArea=CCRectMake(0,G_SH-430,150,70)},
        {stepId=6,flickerPos=ccp(85,G_SH-480),toStepId=6,noSallowArea=CCRectMake(0,G_SH-500,150,70)},
        {stepId=7,flickerPos=ccp(G_SW-80,G_SH-240),toStepId=7},
        {stepId=8,flickerPos=ccp(G_SW-80,G_SH-370),toStepId=8},
        {stepId=9,flickerPos=ccp(G_SW-80,G_SH-500),toStepId=9},
        {stepId=10,flickerPos=ccp(G_SW-80,G_SH-630),toStepId=10},
        {stepId=11,flickerPos=ccp(320,G_SH-125),toStepId=11},
    },
    --挑战塔防{难度}第{1}关并胜利（前端显示：若参数小于10000为{简单}，否则为{困难}；若参数大于10000，则减去10000后为第{1}关的参数）
    {
        {stepId=1,flickerPos=ccp(G_SW-95,G_SH-485),delay=1.1,toStepId=0}
    },
},
--章节13
{
    --科技中心达到X级
    {
        {stepId=1,flickerPos=ccp(165,50),toStepId=1},
        {},
        {},
        {stepId=4,flickerPos=ccp(500,50),toStepId=0},
    },
    --任意M个科技达到N级
    {
        {stepId=1,flickerPos=ccp(500,G_SH-120),toStepId=1},
        {stepId=2,flickerPos=ccp(G_SW-124, G_SH-360-G_is5x(200, 160)*2),toStepId=11},
        {stepId=3,flickerPos=ccp(G_SW-124, G_SH-360-G_is5x(200, 160)),toStepId=11},
        {stepId=4,flickerPos=ccp(G_SW-124, G_SH-360),toStepId=11},
        {stepId=5,flickerPos=ccp(G_SW*0.5, G_is5x(G_SH-360-80, G_SH-360)-G_is5x(200, 160)*2),toStepId=11},
        {stepId=6,flickerPos=ccp(G_SW*0.5, G_is5x(G_SH-360-80, G_SH-360)-G_is5x(200, 160)),toStepId=11},
        {stepId=7,flickerPos=ccp(G_SW*0.5, G_is5x(G_SH-360-80, G_SH-360)),toStepId=11},
        {stepId=8,flickerPos=ccp(124, G_SH-360-G_is5x(200, 160)*2),toStepId=11},
        {stepId=9,flickerPos=ccp(124, G_SH-360-G_is5x(200, 160)),toStepId=11},
        {stepId=10,flickerPos=ccp(124,G_SH-360),toStepId=11},
        {stepId=11,flickerPos=ccp(470,G_SH-865+ix_space),toStepId=0}
    },
    --仓库达到X级
    {
        {stepId=1,flickerPos=ccp(165,50),toStepId=1},
        {},
        {},
        {stepId=4,flickerPos=ccp(500,50),toStepId=0},
        {stepId=5,flickerPos=ccp(G_SW/2,50),toStepId=1},
    },
    --拥有x个等级x的将领
    {
        {stepId=1,flickerPos=ccp(G_SW*0.5,G_SH-220),toStepId=2},
        {stepId=2,flickerPos=ccp(90,G_SH-310),toStepId=3},
        {stepId=3,flickerPos=ccp(G_SW*0.5,G_SH-470),toStepId=0},
    },
    --指挥官等级达到x级
    {
        {type="jq38",index=5,picType=3,r={u={{r1=130000,index=1},{r2=130000,index=2},{r3=130000,index=3},{gold=30000,index=4},{r4=30000,index=5}}},num={15}},
    },
    --挑战关卡第X关并胜利
    {
        {stepId=1,flickerPos=ccp(G_SW/2,G_SH-260),toStepId=0,delay=0.6,noSallowArea=CCRectMake(0,G_SH-360,G_SW,200)}
    },
},
--章节14
{
    --主基地达到X级
    {
        {stepId=1,flickerPos=ccp(165,50),toStepId=1},
        {},
        {},
        {stepId=4,flickerPos=ccp(500,50),toStepId=0},
    },
    --任一造船厂达到X级
    {
        {stepId=1,flickerPos=ccp(165,50),toStepId=1},
        {},
        {},
        {stepId=4,flickerPos=ccp(500,50),toStepId=0},
    },
    --拥有M个N级内矿建筑
    {
        {stepId=1,flickerPos=ccp(570,G_SH-335),toStepId=6},
        {stepId=2,flickerPos=ccp(570,G_SH-465),toStepId=7},
        {stepId=3,flickerPos=ccp(570,G_SH-595),toStepId=8},
        {stepId=4,flickerPos=ccp(500,50),toStepId=0},
        {stepId=5,flickerPos=ccp(165,50),toStepId=5},
        {stepId=6,flickerPos=ccp(G_SW/2,G_SH-725),toStepId=0},
        {stepId=7,flickerPos=ccp(G_SW/2,G_SH-855),toStepId=0},
        {stepId=8,flickerPos=ccp(G_SW/2,G_SH-985),toStepId=0},
    },
    --统率等级达到X级
    {
        {stepId=1,flickerPos=ccp(250,G_SH-660),toStepId=2},
        {stepId=2,flickerPos=ccp(G_SW-195,G_SH/2-152),toStepId=2},
        {stepId=3,flickerPos=ccp(G_SW-100,G_SH-485),toStepId=2},
    },
    --装配M个N级及以上的配件
    {
        {stepId=1,flickerPos=ccp(G_SW/2,G_SH/2+G_is5x(190,130)),delay=1.3,toStepId=15},
        {stepId=2,flickerPos=ccp(G_SW/8,G_SH-120),toStepId=2},
        {stepId=3,flickerPos=ccp(G_SW*3/8,G_SH-120),toStepId=3},
        {stepId=4,flickerPos=ccp(G_SW*5/8,G_SH-120),toStepId=4},
        {stepId=5,flickerPos=ccp(G_SW*7/8,G_SH-120),toStepId=5},
        {stepId=6,flickerPos=ccp(82, G_SH - 240 - G_is5x(20,10)),toStepId=14},
        {stepId=7,flickerPos=ccp(G_SW - 82, G_SH - 240 - G_is5x(20,10)),toStepId=14},
        {stepId=8,flickerPos=ccp(82, G_SH - 240 - G_is5x(20,10) - G_is5x(135,110)),toStepId=14},
        {stepId=9,flickerPos=ccp(G_SW - 82, G_SH - 240 - G_is5x(20,10) - G_is5x(135,110)),toStepId=14},
        {stepId=10,flickerPos=ccp(82, G_SH - 240 - G_is5x(20,10) - G_is5x(135,110) * 2),toStepId=14},
        {stepId=11,flickerPos=ccp(G_SW - 82, G_SH - 240 - G_is5x(20,10) - G_is5x(135,110) * 2),toStepId=14},
        {stepId=12,flickerPos=ccp(82, G_SH - 240 - G_is5x(20,10) - G_is5x(135,110) * 3),toStepId=14},
        {stepId=13,flickerPos=ccp(G_SW - 82, G_SH - 240 - G_is5x(20,10) - G_is5x(135,110) * 3),toStepId=14},
        {stepId=14,flickerPos=ccp(G_SW/2-160,G_SH/2-190),toStepId=14},
        {stepId=15,flickerPos=ccp(99999,99999),toStepId=15,noSallowArea=CCRectMake(0,0,G_SW,G_SH)},
        {stepId=16,flickerPos=ccp(82, G_SH - 240 - G_is5x(20,10)),toStepId=24},
        {stepId=17,flickerPos=ccp(G_SW - 82, G_SH - 240 - G_is5x(20,10)),toStepId=24},
        {stepId=18,flickerPos=ccp(82, G_SH - 240 - G_is5x(20,10) - G_is5x(135,110)),toStepId=24},
        {stepId=19,flickerPos=ccp(G_SW - 82, G_SH - 240 - G_is5x(20,10) - G_is5x(135,110)),toStepId=24},
        {stepId=20,flickerPos=ccp(82, G_SH - 240 - G_is5x(20,10) - G_is5x(135,110) * 2),toStepId=24},
        {stepId=21,flickerPos=ccp(G_SW - 82, G_SH - 240 - G_is5x(20,10) - G_is5x(135,110) * 2),toStepId=24},
        {stepId=22,flickerPos=ccp(82, G_SH - 240 - G_is5x(20,10) - G_is5x(135,110) * 3),toStepId=24},
        {stepId=23,flickerPos=ccp(G_SW - 82, G_SH - 240 - G_is5x(20,10) - G_is5x(135,110) * 3),toStepId=24},
        {stepId=24,flickerPos=ccp(190, G_SH - G_is5x(210,175)),toStepId=25},
        {stepId=25,flickerPos=ccp(G_is5x(G_SW/2,G_SW/2-70), G_SH-G_is5x(955,790)),toStepId=25},
    },
    --挑战塔防{难度}第{1}关并胜利（前端显示：若参数小于10000为{简单}，否则为{困难}；若参数大于10000，则减去10000后为第{1}关的参数）
    {
        {stepId=1,flickerPos=ccp(G_SW-95,G_SH-485),delay=1.1,toStepId=0}
    },
},
--章节15
{
    --科技中心达到X级
    {
        {stepId=1,flickerPos=ccp(165,50),toStepId=1},
        {},
        {},
        {stepId=4,flickerPos=ccp(500,50),toStepId=0},
    },
    --拥有M个N级内矿建筑
    {
        {stepId=1,flickerPos=ccp(570,G_SH-335),toStepId=6},
        {stepId=2,flickerPos=ccp(570,G_SH-465),toStepId=7},
        {stepId=3,flickerPos=ccp(570,G_SH-595),toStepId=8},
        {stepId=4,flickerPos=ccp(500,50),toStepId=0},
        {stepId=5,flickerPos=ccp(165,50),toStepId=5},
        {stepId=6,flickerPos=ccp(G_SW/2,G_SH-725),toStepId=0},
        {stepId=7,flickerPos=ccp(G_SW/2,G_SH-855),toStepId=0},
        {stepId=8,flickerPos=ccp(G_SW/2,G_SH-985),toStepId=0},
    },
    --任意M个科技达到N级
    {
        {stepId=1,flickerPos=ccp(500,G_SH-120),toStepId=1},
        {stepId=2,flickerPos=ccp(G_SW-124, G_SH-360-G_is5x(200, 160)*2),toStepId=11},
        {stepId=3,flickerPos=ccp(G_SW-124, G_SH-360-G_is5x(200, 160)),toStepId=11},
        {stepId=4,flickerPos=ccp(G_SW-124, G_SH-360),toStepId=11},
        {stepId=5,flickerPos=ccp(G_SW*0.5, G_is5x(G_SH-360-80, G_SH-360)-G_is5x(200, 160)*2),toStepId=11},
        {stepId=6,flickerPos=ccp(G_SW*0.5, G_is5x(G_SH-360-80, G_SH-360)-G_is5x(200, 160)),toStepId=11},
        {stepId=7,flickerPos=ccp(G_SW*0.5, G_is5x(G_SH-360-80, G_SH-360)),toStepId=11},
        {stepId=8,flickerPos=ccp(124, G_SH-360-G_is5x(200, 160)*2),toStepId=11},
        {stepId=9,flickerPos=ccp(124, G_SH-360-G_is5x(200, 160)),toStepId=11},
        {stepId=10,flickerPos=ccp(124,G_SH-360),toStepId=11},
        {stepId=11,flickerPos=ccp(470,G_SH-865+ix_space),toStepId=0}
    },
    --改船厂达到X级
    {
        {stepId=1,flickerPos=ccp(165,50),toStepId=1},
        {},
        {},
        {stepId=4,flickerPos=ccp(500,50),toStepId=0},
        {stepId=5,flickerPos=ccp(G_SW/2,50),toStepId=1},
    },
    --拥有x个等级x的将领
    {
        {stepId=1,flickerPos=ccp(G_SW-110,G_SH-200),toStepId=2},
        {stepId=2,flickerPos=ccp(G_SW-130,G_SH-530),toStepId=3},
        {stepId=3,flickerPos=ccp(G_SW/2,150),toStepId=4},
        {stepId=4,flickerPos=ccp(G_SW-60,G_SH-40),toStepId=5},
        {stepId=5,flickerPos=ccp(G_SW-110,G_SH-360),toStepId=6},
        {stepId=6,flickerPos=ccp(G_SW-190,G_SH-170),toStepId=7},
        {stepId=7,flickerPos=ccp(G_SW/2,65),toStepId=0},
    },
    --挑战关卡第X关并胜利
    {
        {stepId=1,flickerPos=ccp(G_SW/2,G_SH-260),toStepId=0,delay=0.6,noSallowArea=CCRectMake(0,G_SH-360,G_SW,200)}
    },
},

-- 不知道指引为啥这样写。。合成的引导顺着写。。。
{
--主基地达到X级
    {
        {stepId=1,flickerPos=ccp(165,50),toStepId=1},
        {},
        {},
        {stepId=4,flickerPos=ccp(500,50),toStepId=0}, 
    },
    --任一造船厂达到X级
    {
        {stepId=1,flickerPos=ccp(165,50),toStepId=1},
        {},
        {},
        {stepId=4,flickerPos=ccp(500,50),toStepId=0},
    },
    {
        {stepId=1,flickerPos=ccp(G_SW/2,G_SH-260),toStepId=0,delay=0.6,noSallowArea=CCRectMake(0,G_SH-360,G_SW,200)}
    },
    --科技中心达到X级
    {
        {stepId=1,flickerPos=ccp(165,50),toStepId=1},
        {},
        {},
        {stepId=4,flickerPos=ccp(500,50),toStepId=0},
        {stepId=5,flickerPos=ccp(G_SW/2,50),toStepId=1},
    },
    --统率等级达到X级
    {
        {stepId=1,flickerPos=ccp(250,G_SH-660),toStepId=2},
        {stepId=2,flickerPos=ccp(G_SW-195,G_SH/2-152),toStepId=2},
        {stepId=3,flickerPos=ccp(G_SW-100,G_SH-485),toStepId=2},
    },
    --任意M个指挥官技能达到N级
    {
        {stepId=1,flickerPos=ccp(250,G_SH-110),toStepId=1},
        {stepId=2,flickerPos=ccp(85,G_SH-195),toStepId=2,noSallowArea=CCRectMake(0,G_SH-220,150,70)},
        {stepId=3,flickerPos=ccp(85,G_SH-270),toStepId=3,noSallowArea=CCRectMake(0,G_SH-290,150,70)},
        {stepId=4,flickerPos=ccp(85,G_SH-340),toStepId=4,noSallowArea=CCRectMake(0,G_SH-360,150,70)},
        {stepId=5,flickerPos=ccp(85,G_SH-410),toStepId=5,noSallowArea=CCRectMake(0,G_SH-430,150,70)},
        {stepId=6,flickerPos=ccp(85,G_SH-480),toStepId=6,noSallowArea=CCRectMake(0,G_SH-500,150,70)},
        {stepId=7,flickerPos=ccp(G_SW-80,G_SH-240),toStepId=7},
        {stepId=8,flickerPos=ccp(G_SW-80,G_SH-370),toStepId=8},
        {stepId=9,flickerPos=ccp(G_SW-80,G_SH-500),toStepId=9},
        {stepId=10,flickerPos=ccp(G_SW-80,G_SH-630),toStepId=10},
        {stepId=11,flickerPos=ccp(320,G_SH-125),toStepId=11},
    },
}

}