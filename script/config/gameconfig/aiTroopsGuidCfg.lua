
--stepId=步骤ID ,clickRect=可点击区域,hasCloseBtn=是否有关闭按钮,hasPanle=是否有面板,panlePos=面板坐标,clickToNext=点击屏幕进入下一步？ arrowDirect=1:向下 2:向上 3:右上    delayTime 可以不配置，显示引导面板的延迟时间
aiTroopsGuidCfg={
	{stepId=1,clickRect=nil,hasCloseBtn=true,hasPanle=true,panlePos=ccp(10,G_SH*0.5),clickToNext=true,arrowDirect=1,arrowPos=ccp(150, 380),showGirl=true,delayTime=0.2,toStepId=2},
	-- {stepId=2,clickRect=CCRectMake(20,G_SH-560,G_SW-40,400),hasCloseBtn=true,hasPanle=true,panlePos=ccp(10,200),clickToNext=true,arrowDirect=2,arrowPos=ccp(G_SW*0.5, G_SH-700),showGirl=false,delayTime=0.2,toStepId=3},
    {stepId=2,clickRect=CCRectMake(G_SW*0.5-90,G_SH-G_is5x(545,545-128),175,60),hasCloseBtn=true,hasPanle=true,panlePos=ccp(10,200),clickToNext=false,arrowDirect=2,arrowPos=ccp(G_SW*0.5, G_SH-G_is5x(700,700-138)),showGirl=false,delayTime=0.2,toStepId=3},
    {stepId=3,clickRect=CCRectMake(62,G_SH-G_is5x(931,931-60),100,100),hasCloseBtn=true,hasPanle=true,panlePos=ccp(10,G_VisibleSizeHeight/2),clickToNext=false,arrowDirect=1,arrowPos=ccp(110, G_SH-G_is5x(740,740-60)),showGirl=true,delayTime=0.2,toStepId=4},
    {stepId=4,clickRect=CCRectMake(30,G_SH-405,220,235),hasCloseBtn=true,hasPanle=false,panlePos=ccp(10,300),clickToNext=false,arrowDirect=2,arrowPos=ccp(130,G_SH-550),showGirl=false,delayTime=0.2,toStepId=5},
    {stepId=5,clickRect=CCRectMake(290,110,160,80),hasCloseBtn=true,hasPanle=false,panlePos=ccp(10,500),clickToNext=false,arrowDirect=1,arrowPos=ccp(360,290),showGirl=false,delayTime=0.2,toStepId=6},
    {stepId=6,clickRect=CCRectMake(425,G_SH-941,165,68),hasCloseBtn=true,hasPanle=false,panlePos=ccp(10,G_VisibleSizeHeight/2),clickToNext=false,arrowDirect=1,arrowPos=ccp(500, G_SH-780),showGirl=false,delayTime=0.2,toStepId=7},
    {stepId=7,clickRect=CCRectMake(50,G_SH-G_is5x(1030,1030-60),165,70),hasCloseBtn=true,hasPanle=true,panlePos=ccp(10,G_VisibleSizeHeight/2),clickToNext=false,arrowDirect=1,arrowPos=ccp(130, G_SH-G_is5x(850,850-60)),showGirl=false,delayTime=0.2,toStepId=8},
    {stepId=8,clickRect=CCRectMake(210,G_SH-170,220,100),hasCloseBtn=true,hasPanle=true,panlePos=ccp(10,G_VisibleSizeHeight/2),clickToNext=false,arrowDirect=2,arrowPos=ccp(320, G_SH-260),showGirl=false,delayTime=0.2,toStepId=9},
    {stepId=9,clickRect=CCRectMake(10,G_SH-400,220,250),hasCloseBtn=true,hasPanle=false,panlePos=ccp(10,300),clickToNext=false,arrowDirect=2,arrowPos=ccp(120, G_SH-500),showGirl=false,delayTime=0.2,toStepId=10},
    {stepId=10,clickRect=CCRectMake(20,G_SH-530,G_SW-40,120),hasCloseBtn=true,hasPanle=true,panlePos=ccp(10,180),clickToNext=true,arrowDirect=1,arrowPos=ccp(9999, 180),showGirl=false,delayTime=0.2,toStepId=11},
    {stepId=11,clickRect=CCRectMake(0,G_SH-835,G_SW,335),hasCloseBtn=true,hasPanle=true,panlePos=ccp(10,G_SH-430),clickToNext=true,arrowDirect=1,arrowPos=ccp(9999, G_SH-G_SH-680),showGirl=false,delayTime=0.2,toStepId=12},
    {stepId=12,clickRect=CCRectMake(0,0,G_SW,G_SH-815),hasCloseBtn=true,hasPanle=true,panlePos=ccp(10,G_SH-550),clickToNext=true,arrowDirect=1,arrowPos=ccp(9999, G_SH-500),showGirl=true,delayTime=0.2,toStepId=nil},
}