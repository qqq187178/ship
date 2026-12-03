
--stepId=步骤ID ,clickRect=可点击区域,hasCloseBtn=是否有关闭按钮,hasPanle=是否有面板,panlePos=面板坐标,clickToNext=点击屏幕进入下一步？ arrowDirect=1:向下 2:向上 3:右上    delayTime 可以不配置，显示引导面板的延迟时间
--showRole 显示角色 1 女左边 2男右边
challengeGuideCfg={
    {stepId=1,hasCloseBtn=true,hasPanle=true,panlePos=ccp(0,G_VisibleSizeHeight/2),clickToNext=true,showRole=1,delayTime=0.2,toStepId=2},
    {stepId=2,hasCloseBtn=true,hasPanle=true,panlePos=ccp(0,500),clickToNext=true,showRole=2,delayTime=0.2,toStepId=nil},

    {stepId=3,clickRect=CCRectMake(167,30,150,80),hasCloseBtn=true,hasPanle=true,panlePos=ccp(0,G_VisibleSizeHeight/2),clickToNext=true,arrowDirect=1,arrowPos=ccp(240,200),showRole=1,delayTime=0.2,toStepId=2},
    {stepId=4,clickRect=CCRectMake(430,226,180,90),hasCloseBtn=true,hasPanle=true,panlePos=ccp(0,500),clickToNext=true,arrowDirect=1,arrowPos=ccp(515,400),showRole=2,delayTime=0.2,toStepId=nil},
}