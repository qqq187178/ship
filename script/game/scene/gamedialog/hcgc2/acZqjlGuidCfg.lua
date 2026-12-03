acZqjlGuidCfg=
{
    -- 出现引导员对话框。
    {stepId=1,clickRect=nil,hasCloseBtn=true,hasPanle=true,panlePos=ccp(0,G_SH/2-165),clickToNext=true,arrowDirect=1,arrowPos=nil,toStepId=2,girlId=1},
    -- 出现引导员对话框，点击33号物品
    {stepId=2,clkCellTb={33},hasCloseBtn=true,hasPanle=false,panlePos=ccp(0,0),clickToNext=false,arrowDirect=1,hasPanle=true,panlePos=ccp(0,0),toStepId=3},
    -- 指引点击界面右上角物品相信信息“i”号
    {stepId=3,clickRect=CCRectMake(G_SW-100,G_SH-160,100,100),hasCloseBtn=true,hasPanle=true,panlePos=ccp(0,400),clickToNext=false,toStepId=4},
    -- 出现引导员对话框，点击×关闭界面
    {stepId=4,clickRect=CCRectMake(G_SW-(G_SW-540)*0.5-83,G_SH-(G_SH-G_getLS(500, 680))*0.5-73,100,100),hasCloseBtn=true,hasPanle=true,panlePos=ccp(0,0),clickToNext=false,toStepId=5},
    -- 出现引导员对话框，框住34号物品。
    {stepId=5,clkCellTb={34},hasCloseBtn=true,hasPanle=true,panlePos=ccp(0,0),clickToNext=false,arrowDirect=1,toStepId=6},
    -- 引导拖动33号物品移动到34号物品。√
    {stepId=6,move=true,cellTb={33,34},toStepId=7},
    -- 出现引导员对话框。
    {stepId=7,clickRect=nil,hasCloseBtn=true,hasPanle=true,panlePos=ccp(0,G_SH/2-165),clickToNext=true,arrowDirect=1,arrowPos=nil,toStepId=8,girlId=1},
    -- 引导拖动34号物品到26号，静置3秒（2秒生产，1秒出现闪电特效）（需要特殊处理）。√
    {stepId=8,move=true,cellTb={34,26},toStepId=9},
    -- 出现引导员对话框，引导点击选中26号物品，并再点击两次。（产出P101→19，P1101→18）（需要特殊处理）√
    {stepId=9,clkCellTb={26, "p101", 19},hasCloseBtn=true,hasPanle=false,panlePos=ccp(0,0),clickToNext=false,arrowDirect=1,toStepId=10},
    {stepId=10,clkCellTb={26, "p1101", 18},hasCloseBtn=true,hasPanle=false,panlePos=ccp(0,0),clickToNext=false,arrowDirect=1,toStepId=11},
    -- 出现引导员对话框，引导点击选中19，并再次点击，收取筹码。√
    {stepId=11,clkCellTb={19},hasCloseBtn=true,hasPanle=false,panlePos=ccp(0,0),clickToNext=false,arrowDirect=1,toStepId=12},
    -- 出现引导员对话框，框住18
    {stepId=12,clickRect=CCRectMake(20,0,150,150),hasCloseBtn=true,hasPanle=true,panlePos=ccp(0,400),clickToNext=false,toStepId=13},
    -- 点击任务界面，点击交付。√
    {stepId=13,clickRect=CCRectMake(G_SW*0.5-42, G_SH-(G_SH-780)*0.5-70-460, 100, 100),hasCloseBtn=true,hasPanle=true,panlePos=ccp(0,0),clickToNext=false,toStepId=14},
    -- 点击×关闭界面。
    {stepId=14,clickRect=CCRectMake(G_SW-(G_SW-540)*0.5-85, G_SH-(G_SH-780)*0.5-70, 100, 100),hasCloseBtn=true,hasPanle=false,panlePos=ccp(0,400),clickToNext=false,toStepId=15},
    -- 出现引导员对话框，框住商店按钮。
    {stepId=15,clickRect=CCRectMake(170,0,150,150),hasCloseBtn=true,hasPanle=true,panlePos=ccp(0,400),clickToNext=false,toStepId=16},
    -- 点击×关闭界面。
    {stepId=16,clickRect=CCRectMake(G_SW-(G_SW-540)*0.5-85, G_SH-(G_SH-660)*0.5-70, 100, 100),hasCloseBtn=true,hasPanle=false,panlePos=ccp(0,400),clickToNext=false,toStepId=17},
    -- 出现引导员对话框，引导点击仓库按钮。
    {stepId=17,clickRect=CCRectMake(320,0,150,150),hasCloseBtn=true,hasPanle=true,panlePos=ccp(0,400),clickToNext=false,toStepId=18},
    -- 出现引导员对话框，结束。√
    {stepId=18,clickRect=nil,hasCloseBtn=true,hasPanle=true,panlePos=ccp(0,G_SH/2-165),clickToNext=true,arrowDirect=1,arrowPos=nil,girlId=1,toStepId=19},
    {stepId=19},
}

