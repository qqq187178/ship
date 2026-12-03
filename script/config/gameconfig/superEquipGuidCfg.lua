
--stepId=步骤ID ,clickRect=可点击区域,hasCloseBtn=是否有关闭按钮,hasPanle=是否有面板,panlePos=面板坐标,clickToNext=点击屏幕进入下一步？ arrowDirect=1:向下 2:向上 3:右上    delayTime 可以不配置，显示引导面板的延迟时间
superEquipGuidCfg={
    {stepId=1,clickRect=CCRectMake(167,30,150,80),hasCloseBtn=true,hasPanle=true,panlePos=ccp(10,G_VisibleSizeHeight/2),clickToNext=false,arrowDirect=1,arrowPos=ccp(240,200),showGirl=true,delayTime=0.2,toStepId=2},
    {stepId=2,clickRect=CCRectMake(365,G_VisibleSizeHeight-780,220,70),hasCloseBtn=true,hasPanle=true,panlePos=ccp(10,G_VisibleSizeHeight-500),clickToNext=true,arrowDirect=1,arrowPos=ccp(465,G_VisibleSizeHeight-600),showGirl=false,delayTime=0.2,toStepId=nil},
}