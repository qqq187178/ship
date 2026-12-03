
--stepId=步骤ID ,clickRect=可点击区域,hasCloseBtn=是否有关闭按钮,hasPanle=是否有面板,panlePos=面板坐标,clickToNext=点击屏幕进入下一步？ arrowDirect=1:向下 2:向上 3:右上    delayTime 可以不配置，显示引导面板的延迟时间
TDGuidCfg={
    {stepId=1,clickRect=CCRectMake(G_SW*0.5,G_SH-400,140,200),hasCloseBtn=true,hasPanle=true,panlePos=ccp(10,220),clickToNext=false,arrowDirect=2,arrowPos=ccp(G_SW*0.62, G_SH-500),showGirl=true,delayTime=0.2,toStepId=2},
    -- {stepId=2,clickRect=CCRectMake(335,G_SH-392,150,70),hasCloseBtn=true,hasPanle=true,panlePos=ccp(10,200),clickToNext=false,arrowDirect=2,arrowPos=ccp(420, G_SH-550),showGirl=true,delayTime=0.2,toStepId=3},
    -- {stepId=3,clickRect=CCRectMake(G_SW-(G_SW-580)*0.5-55,G_SH-(G_SH-880)*0.5-55,60,60),hasCloseBtn=true,hasPanle=true,panlePos=ccp(10,200),clickToNext=false,arrowDirect=2,arrowPos=ccp(590,G_SH-300),girlPosY=100,showGirl=true,delayTime=0.2,toStepId=4},
    
    -- {stepId=4,clickRect=CCRectMake(G_SW-172,G_SH-410-105,145,60),hasCloseBtn=true,hasPanle=true,panlePos=ccp(10,200),clickToNext=false,arrowDirect=2,arrowPos=ccp(550, G_SH-660),showGirl=true,delayTime=0.2,toStepId=5},
    {stepId=2,clickRect=CCRectMake(20,G_SH-200,160,100),hasCloseBtn=true,hasPanle=true,panlePos=ccp(10,300),clickToNext=false,arrowDirect=2,arrowPos=ccp(110, G_SH-310),showGirl=true,girlPosX=300,delayTime=0.2,toStepId=3},
    {stepId=3,clickRect=CCRectMake(130,G_SH-485,150,90),hasCloseBtn=true,hasPanle=true,panlePos=ccp(10,200),clickToNext=false,arrowDirect=2,arrowPos=ccp(205, G_SH-595),showGirl=true,girlPosX=300,delayTime=0.2,toStepId=4},
    {stepId=4,clickRect=CCRectMake(158+20,G_SH-398+20,50,50),hasCloseBtn=true,hasPanle=true,panlePos=ccp(10,200),clickToNext=false,arrowDirect=2,arrowPos=ccp(205, G_SH-505),showGirl=true,girlPosX=300,delayTime=0.2,toStepId=5},
    {stepId=5,clickRect=nil,hasCloseBtn=true,hasPanle=true,panlePos=ccp(10,200),clickToNext=true,arrowDirect=2,arrowPos=ccp(G_SW*0.5, 200),showGirl=true,delayTime=0.2,toStepId=6},    
    {stepId=6,clickRect=CCRectMake(158-10+300,G_SH-398-10+270,90+20,90+20),hasCloseBtn=true,hasPanle=true,panlePos=ccp(10,200),clickToNext=false,arrowDirect=2,arrowPos=ccp(205+300, G_SH-505+270),showGirl=true,girlPosX=300,delayTime=5.2,toStepId=nil},

    {stepId=9,clickRect=nil,hasCloseBtn=true,hasPanle=true,panlePos=ccp(10,200),clickToNext=true,arrowDirect=2,arrowPos=ccp(G_SW*0.5, 200),showGirl=true,delayTime=0.2,toStepId=nil},    
    {stepId=10,clickRect=nil,hasCloseBtn=true,hasPanle=true,panlePos=ccp(10,200),clickToNext=true,arrowDirect=2,arrowPos=ccp(G_SW*0.5, 200),showGirl=true,delayTime=0.2,toStepId=nil},  
    {stepId=11,clickRect=nil,hasCloseBtn=true,hasPanle=true,panlePos=ccp(10,200),clickToNext=true,arrowDirect=2,arrowPos=ccp(G_SW*0.5, 200),showGirl=true,delayTime=0.2,toStepId=nil},  
    
    
}