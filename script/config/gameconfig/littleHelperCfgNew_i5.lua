i5_space=90
ix_addH = G_isIphoneX() == true and 120 or 0
littleHelperCfg=
{

--指挥中心
{stepId=1,clickRect=CCRectMake(190,740+ix_addH,200,200),hasCloseBtn=true,hasPanle=true,panlePos=ccp(20,480+ix_addH),panleAnchor=ccp(0,0),clickToNext=false,arrowDirect=2,arrowPos=ccp(290,605+ix_addH),delayTime=0,toStepId=2},
{stepId=2,clickRect=nil,hasCloseBtn=true,hasPanle=true,panlePos=ccp(10,G_isIphoneX() == true and 200 or 400),panleAnchor=ccp(0,0),clickToNext=true,arrowDirect=1,arrowPos=ccp(100,100),showGirl=true,delayTime=0.2,toStepId=nil},
--造船厂
{stepId=3,clickRect=CCRectMake(410,270+ix_addH,200,150),hasCloseBtn=true,hasPanle=true,panlePos=ccp(630,680+ix_addH),panleAnchor=ccp(1,0),clickToNext=false,arrowDirect=1,arrowPos=ccp(520,510+ix_addH),delayTime=0,toStepId=4},
{stepId=4,clickRect=nil,hasCloseBtn=true,hasPanle=true,panlePos=ccp(10,G_isIphoneX() == true and 200 or 400),panleAnchor=ccp(0,0),clickToNext=true,arrowDirect=1,arrowPos=ccp(100,100),showGirl=true,delayTime=0.2,toStepId=nil},
--资源建筑
{stepId=5,clickRect=CCRectMake(337,335+i5_space+ix_addH,150,110),hasCloseBtn=true,hasPanle=true,panlePos=ccp(360,50+i5_space+ix_addH),panleAnchor=ccp(0.5,0),clickToNext=false,arrowDirect=2,arrowPos=ccp(415,225+i5_space+ix_addH),delayTime=0,toStepId=6},
{stepId=6,clickRect=nil,hasCloseBtn=true,hasPanle=true,panlePos=ccp(10,G_isIphoneX() == true and 200 or 400),panleAnchor=ccp(0,0),clickToNext=true,arrowDirect=1,arrowPos=ccp(100,100),showGirl=true,delayTime=0.2,toStepId=nil},
--科研中心
{stepId=7,clickRect=CCRectMake(338,470+ix_addH,180,160),hasCloseBtn=true,hasPanle=true,panlePos=ccp(270,280+ix_addH),panleAnchor=ccp(0.5,0),clickToNext=false,arrowDirect=2,arrowPos=ccp(425,385+ix_addH),delayTime=0,toStepId=8},
{stepId=8,clickRect=nil,hasCloseBtn=true,hasPanle=true,panlePos=ccp(10,G_isIphoneX() == true and 200 or 400),panleAnchor=ccp(0,0),clickToNext=true,arrowDirect=1,arrowPos=ccp(100,100),showGirl=true,delayTime=0.2,toStepId=nil},
--活动
{stepId=9,clickRect=CCRectMake(545,870+i5_space+(G_isIphoneX() == true and 100 or 0),80,80),hasCloseBtn=true,hasPanle=true,panlePos=ccp(630,645+i5_space+(G_isIphoneX() == true and 100 or 0)),panleAnchor=ccp(1,0),clickToNext=false,arrowDirect=2,arrowPos=ccp(589,765+i5_space+(G_isIphoneX() == true and 100 or 0)),delayTime=0,toStepId=10},
{stepId=10,clickRect=nil,hasCloseBtn=true,hasPanle=true,panlePos=ccp(10,400),panleAnchor=ccp(0,0),clickToNext=true,arrowDirect=1,arrowPos=ccp(100,100),showGirl=true,delayTime=0.2,toStepId=nil},
--登录
{stepId=11,clickRect=CCRectMake(465,870+i5_space+(G_isIphoneX() == true and 100 or 0),80,80),hasCloseBtn=true,hasPanle=true,panlePos=ccp(420,645+i5_space+(G_isIphoneX() == true and 100 or 0)),panleAnchor=ccp(0.5,0),clickToNext=false,arrowDirect=2,arrowPos=ccp(510,765+i5_space+(G_isIphoneX() == true and 100 or 0)),delayTime=0,toStepId=12},
{stepId=12,clickRect=nil,hasCloseBtn=true,hasPanle=true,panlePos=ccp(10,400),panleAnchor=ccp(0,0),clickToNext=true,arrowDirect=1,arrowPos=ccp(100,100),showGirl=true,delayTime=0.2,toStepId=nil},

--造船厂
{stepId=13,clickRect=CCRectMake(410,270+ix_addH,200,150),hasCloseBtn=true,hasPanle=true,panlePos=ccp(630,680+ix_addH),panleAnchor=ccp(1,0),clickToNext=false,arrowDirect=1,arrowPos=ccp(520,510+ix_addH),delayTime=0,toStepId=14},
{stepId=14,clickRect=CCRectMake(220,890+i5_space+(G_isIphoneX() == true and 110 or 0),200,80),hasCloseBtn=true,hasPanle=true,panlePos=ccp(330,730+(G_isIphoneX() == true and 100 or 0)),panleAnchor=ccp(0.5,0),clickToNext=false,arrowDirect=2,arrowPos=ccp(330,865+(G_isIphoneX() == true and 100 or 0)),delayTime=0.2,toStepId=15},
{stepId=15,clickRect=nil,hasCloseBtn=true,hasPanle=true,panlePos=ccp(10,G_isIphoneX() == true and 200 or 400),panleAnchor=ccp(0,0),clickToNext=true,arrowDirect=1,arrowPos=ccp(100,100),showGirl=true,delayTime=0.2,toStepId=nil},

--人物信息  升级统御
{stepId=16,clickRect=CCRectMake(-5,785+i5_space*2+ix_addH,130,175),hasCloseBtn=true,hasPanle=true,panlePos=ccp(10,550+i5_space*2+ix_addH),panleAnchor=ccp(0,0),clickToNext=false,arrowDirect=6,arrowPos=ccp(195,685+i5_space*2+ix_addH),delayTime=0,toStepId=17},
{stepId=17,clickRect=CCRectMake(505,320+i5_space+25+ix_addH,110,110),hasCloseBtn=true,hasPanle=true,panlePos=ccp(10,543+i5_space+ix_addH),panleAnchor=ccp(0,0),clickToNext=false,arrowDirect=2,arrowPos=ccp(560,218+i5_space+25+ix_addH),delayTime=0,showGirl=true,toStepId=nil},-- do(-85)
--升级技能
{stepId=18,clickRect=CCRectMake(-5,785+i5_space*2+ix_addH,130,175),hasCloseBtn=true,hasPanle=true,panlePos=ccp(10,550+i5_space*2+ix_addH),panleAnchor=ccp(0,0),clickToNext=false,arrowDirect=6,arrowPos=ccp(195,685+i5_space*2+ix_addH),delayTime=0,toStepId=19},
{stepId=19,clickRect=CCRectMake(220,870+i5_space+ix_addH,200,110),hasCloseBtn=true,hasPanle=true,panlePos=ccp(320,650+i5_space+ix_addH),panleAnchor=ccp(0.5,0),clickToNext=false,arrowDirect=2,arrowPos=ccp(325,765+i5_space+ix_addH),delayTime=0.2,toStepId=20},-- do(-85)
{stepId=20,clickRect=CCRectMake(494,731+i5_space+(G_isIphoneX() == true and 115 or 0),110,110),hasCloseBtn=true,hasPanle=true,panlePos=ccp(10,200+i5_space+ix_addH),panleAnchor=ccp(0,0),clickToNext=false,arrowDirect=2,arrowPos=ccp(550,625+i5_space+ix_addH),delayTime=0,showGirl=true,toStepId=nil},-- do(-85)

--科研中心升级科技
{stepId=21,clickRect=CCRectMake(338,470+ix_addH,180,160),hasCloseBtn=true,hasPanle=true,panlePos=ccp(270,280+ix_addH),panleAnchor=ccp(0.5,0),clickToNext=false,arrowDirect=2,arrowPos=ccp(425,385+ix_addH),delayTime=0,toStepId=22},
{stepId=22,clickRect=CCRectMake(310,880+i5_space+ix_addH,310,90),hasCloseBtn=true,hasPanle=true,panlePos=ccp(450,730+ix_addH),panleAnchor=ccp(0.5,0),clickToNext=false,arrowDirect=2,arrowPos=ccp(460,865+ix_addH),delayTime=0.2,toStepId=23},
{stepId=23,clickRect=nil,hasCloseBtn=true,hasPanle=true,panlePos=ccp(10,G_isIphoneX() == true and 200 or 400),panleAnchor=ccp(0,0),clickToNext=true,arrowDirect=1,arrowPos=ccp(100,100),showGirl=true,delayTime=0.2,toStepId=nil},


--找点刺激 幸运抽奖
{stepId=24,clickRect=CCRectMake(385,870+i5_space+(G_isIphoneX() == true and 100 or 0),80,80),hasCloseBtn=true,hasPanle=true,panlePos=ccp(630,645+i5_space+(G_isIphoneX() == true and 100 or 0)),panleAnchor=ccp(1,0),clickToNext=false,arrowDirect=2,arrowPos=ccp(430,765+i5_space+(G_isIphoneX() == true and 100 or 0)),delayTime=0,toStepId=25},
{stepId=25,clickRect=nil,hasCloseBtn=true,hasPanle=true,panlePos=ccp(10,400),panleAnchor=ccp(0,0),clickToNext=true,arrowDirect=1,arrowPos=ccp(100,100),delayTime=0.2,showGirl=true,toStepId=nil},

--世界聊天
{stepId=26,clickRect=CCRectMake(110,105,530,60),hasCloseBtn=true,hasPanle=true,panlePos=ccp(360,250+i5_space),panleAnchor=ccp(0.5,0),clickToNext=false,arrowDirect=1,arrowPos=ccp(370,270),delayTime=0,toStepId=27},
{stepId=27,clickRect=nil,hasCloseBtn=true,hasPanle=true,panlePos=ccp(10,400+i5_space),panleAnchor=ccp(0,0),clickToNext=true,arrowDirect=1,arrowPos=ccp(100,100),delayTime=0,showGirl=true,toStepId=nil},
--加好友
{stepId=28,clickRect=nil,hasCloseBtn=true,hasPanle=true,panlePos=ccp(10,400+i5_space),panleAnchor=ccp(0,0),clickToNext=true,arrowDirect=1,arrowPos=ccp(100,100),delayTime=0,showGirl=true,toStepId=29},
{stepId=29,clickRect=nil,hasCloseBtn=true,hasPanle=true,panlePos=ccp(10,400+i5_space),panleAnchor=ccp(0,0),clickToNext=true,arrowDirect=1,arrowPos=ccp(100,100),delayTime=0.2,showGirl=true,toStepId=nil},
--查看排行榜
{stepId=30,clickRect=nil,hasCloseBtn=true,hasPanle=true,panlePos=ccp(10,400+i5_space),panleAnchor=ccp(0,0),clickToNext=true,arrowDirect=1,arrowPos=ccp(100,100),delayTime=0,showGirl=true,toStepId=nil},


--关卡
{stepId=31,clickRect=CCRectMake(123,-3,100,110),hasCloseBtn=true,hasPanle=true,panlePos=ccp(8,275),panleAnchor=ccp(0,0),clickToNext=false,arrowDirect=1,arrowPos=ccp(177,215),delayTime=0,toStepId=32},
{stepId=32,clickRect=nil,hasCloseBtn=true,hasPanle=true,panlePos=ccp(10,400+i5_space),panleAnchor=ccp(0,0),clickToNext=true,arrowDirect=1,arrowPos=ccp(100,100),delayTime=0.2,showGirl=true,toStepId=nil},

--世界 掠夺玩家
{stepId=33,clickRect=CCRectMake(0,15,120,120),hasCloseBtn=true,hasPanle=true,panlePos=ccp(10,280),panleAnchor=ccp(0,0),clickToNext=false,arrowDirect=1,arrowPos=ccp(57,235),delayTime=0,toStepId=34},
{stepId=34,clickRect=nil,hasCloseBtn=true,hasPanle=true,panlePos=ccp(10,400+i5_space),panleAnchor=ccp(0,0),clickToNext=true,arrowDirect=1,arrowPos=ccp(100,100),delayTime=0.2,showGirl=true,toStepId=nil},

--世界 掠夺玩家
{stepId=35,clickRect=CCRectMake(0,15,120,120),hasCloseBtn=true,hasPanle=true,panlePos=ccp(10,280),panleAnchor=ccp(0,0),clickToNext=false,arrowDirect=1,arrowPos=ccp(57,235),delayTime=0,toStepId=36},
{stepId=36,clickRect=nil,hasCloseBtn=true,hasPanle=true,panlePos=ccp(10,400+i5_space),panleAnchor=ccp(0,0),clickToNext=true,arrowDirect=1,arrowPos=ccp(100,100),delayTime=0.2,showGirl=true,toStepId=nil},

--任务
{stepId=37,clickRect=CCRectMake(317,-3,100,110),hasCloseBtn=true,hasPanle=true,panlePos=ccp(360,275),panleAnchor=ccp(0.5,0),clickToNext=false,arrowDirect=1,arrowPos=ccp(367,215),delayTime=0,toStepId=38},
{stepId=38,clickRect=CCRectMake(310,880+i5_space+(G_isIphoneX() == true and 110 or 0),310,90),hasCloseBtn=true,hasPanle=true,panlePos=ccp(450,730+(G_isIphoneX() == true and 110 or 0)),panleAnchor=ccp(0.5,0),clickToNext=false,arrowDirect=2,arrowPos=ccp(460,865+(G_isIphoneX() == true and 110 or 0)),delayTime=0.2,toStepId=39},
{stepId=39,clickRect=nil,hasCloseBtn=true,hasPanle=true,panlePos=ccp(10,400+i5_space),panleAnchor=ccp(0,0),clickToNext=true,arrowDirect=1,arrowPos=ccp(100,100),delayTime=0.2,showGirl=true,toStepId=nil},

--军团
{stepId=40,clickRect=CCRectMake(350,600+ix_addH,180,170),hasCloseBtn=true,hasPanle=true,panlePos=ccp(380,380+ix_addH),panleAnchor=ccp(0.5,0),clickToNext=false,arrowDirect=2,arrowPos=ccp(440,500+ix_addH),delayTime=0,toStepId=41},
{stepId=41,clickRect=nil,hasCloseBtn=true,hasPanle=true,panlePos=ccp(10,400),panleAnchor=ccp(0,0),clickToNext=true,arrowDirect=1,arrowPos=ccp(100,100),delayTime=0.2,showGirl=true,toStepId=nil},

--资源加速
{stepId=42,clickRect=CCRectMake(122,890+i5_space*2+(G_isIphoneX() == true and 110 or 0),400,70),hasCloseBtn=true,hasPanle=true,panlePos=ccp(330,665+i5_space*2+(G_isIphoneX() == true and 110 or 0)),panleAnchor=ccp(0.5,0),clickToNext=false,arrowDirect=2,arrowPos=ccp(330,785+i5_space*2+(G_isIphoneX() == true and 110 or 0)),delayTime=0,toStepId=43},
{stepId=43,clickRect=nil,hasCloseBtn=true,hasPanle=true,panlePos=ccp(10,400),panleAnchor=ccp(0,0),clickToNext=true,arrowDirect=1,arrowPos=ccp(100,100),delayTime=0.2,showGirl=true,toStepId=nil},

--新幸运探宝
{stepId=44,clickRect=CCRectMake(110,260+ix_addH,200,200),hasCloseBtn=true,hasPanle=true,panlePos=ccp(20,700+ix_addH),panleAnchor=ccp(0,0),clickToNext=false,arrowDirect=1,arrowPos=ccp(170,580+ix_addH),delayTime=0,toStepId=45},
{stepId=45,clickRect=CCRectMake(218,890+i5_space+ix_addH,200,80),hasCloseBtn=true,hasPanle=true,panlePos=ccp(450,730+ix_addH),panleAnchor=ccp(0.5,0),clickToNext=false,arrowDirect=2,arrowPos=ccp(320,865+ix_addH),delayTime=0.2,toStepId=46},
{stepId=46,clickRect=nil,hasCloseBtn=true,hasPanle=true,panlePos=ccp(10,400),panleAnchor=ccp(0,0),clickToNext=true,arrowDirect=1,arrowPos=ccp(100,100),delayTime=0.2,showGirl=true,toStepId=nil},
}