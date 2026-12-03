
--stepId=步骤ID ,clickRect=可点击区域,hasCloseBtn=是否有关闭按钮,hasPanle=是否有面板,panlePos=面板坐标,clickToNext=点击屏幕进入下一步？ arrowDirect=1:向下 2:向上 3:右上    delayTime 可以不配置，显示引导面板的延迟时间
accessoryGuidCfg={
    {stepId=1,clickRect=CCRectMake(442,G_VisibleSizeHeight-245,170,90),hasCloseBtn=true,hasPanle=true,panlePos=ccp(10,G_VisibleSizeHeight-700),clickToNext=false,arrowDirect=2,arrowPos=ccp(520,G_VisibleSizeHeight-360),delayTime=0.2,toStepId=2},
    {stepId=2,clickRect=CCRectMake(526,G_VisibleSizeHeight-382,90,90),hasCloseBtn=true,hasPanle=true,panlePos=ccp(10,G_VisibleSizeHeight-800),clickToNext=false,arrowDirect=2,arrowPos=ccp(566,G_VisibleSizeHeight-500),delayTime=0.2,toStepId=3},
}