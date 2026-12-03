acJscs2Tab2=commonDialog:new()

function acJscs2Tab2:new()
    local nc={}
    setmetatable(nc, self)
    self.__index=self

    return nc
end 

function acJscs2Tab2:init(layerNum,parent)
    self.bgLayer=CCLayer:create()
    self.layerNum=layerNum
    self.parent=parent

    self:initTableView()
    return self.bgLayer
end

function acJscs2Tab2:initTableView()
    local vo=acJscs2VoApi:getAcVo()
    --处理审核版替换文字
    local infoLable = "ac_jscs2_info"
    local infoParamTb = {{vo.acCfg.getNums[2]},{nil},{nil},{nil},{nil}}
    if base.harmonyversion==1 then
        local rewardData = G_getShenHeAward("default")
        local reward = FormatItem(rewardData,nil,true)[1]
        infoLable = "sh_ac_jscs2_info"
        infoParamTb = {{vo.acCfg.getNums[2],reward.name},{nil},{reward.name},{nil},{nil}}
    end
    
    --Banner 活动时间 info
    G_addSp(self.bgLayer, ccp(0, 0), "ac_jscs2_bottom.png", {anchorCcp = ccp(0, 0)})
    G_addSp(self.bgLayer, ccp(G_SW/2, G_SH-1100), "ac_jscs2_Tab1_bottom.png", {anchorCcp = ccp(0.5, 0)})
    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    local tab2Banner =CCSprite:create("public/acJscs2/ac_jscs2_Banner.jpg")
    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    tab2Banner:setAnchorPoint(ccp(1,1))
    tab2Banner:setPosition(G_SW,G_SH-155)
    --self.tab2Banner:setScale(G_SW/self.tab2Banner:getContentSize().width)
    self.bgLayer:addChild(tab2Banner)
    G_addSp(tab2Banner, ccp(0, 0), "ac_jscs2_Tab2_girl.png", {anchorCcp = ccp(0, 0)})

    local timeLb1,timeLb2 =G_addAcTime(tab2Banner, vo.st, vo.acEt, ccp(G_getW(tab2Banner)/2, G_getH(tab2Banner) - 5), {anchorCcp=ccp(0.5,1), type=1, fsize=22})
    timeLb1:setColor(G_attributeColor)
    timeLb2:setColor(G_attributeColor)
    G_addInfoBtn(tab2Banner, self.layerNum, ccp(G_SW - 5, G_getH(tab2Banner)-5), 5, infoLable,{touchNum=5, scale=1,paramTb=infoParamTb,anchorCcp=ccp(1,1)})

    -- 任务1背景
    self.task1BkgPos = {0,G_SH-150-5-G_getH(tab2Banner)}
    local tab2Task1Bkg = LuaCCScale9Sprite:createWithSpriteFrameName("ac_jscs2_Tab2_taskbkg.png",CCRect(0, 0, 622, 252),function()end)
    tab2Task1Bkg:setTouchPriority(-(self.layerNum-1)*20-0)
    tab2Task1Bkg:setContentSize(CCSizeMake(G_SW,G_is5x(310,270)))--270
    tab2Task1Bkg:setVisible(true)
    tab2Task1Bkg:setAnchorPoint(ccp(0,1))
    tab2Task1Bkg:setPosition(self.task1BkgPos[1],self.task1BkgPos[2])
    self.bgLayer:addChild(tab2Task1Bkg,2)

    --任务1描述，奖励道具展示
    G_addLb(tab2Task1Bkg,ccp(G_SW/2,G_getH(tab2Task1Bkg)-10),getlocal("ac_jscs2_lb4",{vo.acCfg.taskList[1][1].value}),G_getLS(22,16),{anchorCcp=ccp(0.5,1),fColor=G_tabTitleColorSelected})
    local task1Reward = FormatItem(vo.acCfg.taskList[1][1].r,nil,true)
    local itemW = 80
    local itemSpace = 20
    local itemNode = CCNode:create()
    itemNode:setContentSize(CCSizeMake(itemSpace * (#task1Reward + 1) + itemW * (#task1Reward),itemW + 10))
    itemNode:setAnchorPoint(ccp(0.5,1))
    itemNode:setPosition(G_SW/2,G_getH(tab2Task1Bkg)-10 - G_is5x(50,35))--150
    itemNode:setScale(G_is5x(1,0.8))
    tab2Task1Bkg:addChild(itemNode,1)
    for k, v in pairs(task1Reward) do
        local itemIcon = G_addItem(itemNode, self.layerNum, ccp(itemSpace + (itemW + itemSpace)*(k - 1),G_getH(itemNode)/2), itemW, v, {anchorCcp=ccp(0,0.5), touchNum=1, isShowNum=true,isHideHasNum=true})
        if v.type=="p" then
            G_showPropDetail2(v.key,itemIcon,nil,nil,self.layerNum,nil,0,nil,-(self.layerNum-1)*20-2)--宝箱
        end
    end
    
    -- 任务2背景
    self.task2BkgPos = {0,G_SH-150-5-G_getH(tab2Banner)-5-G_getH(tab2Task1Bkg)}
    local tab2Task2Bkg = LuaCCScale9Sprite:createWithSpriteFrameName("ac_jscs2_Tab2_taskbkg.png",CCRect(0, 0, 622, 252),function()end)
    tab2Task2Bkg:setTouchPriority(-(self.layerNum-1)*20-0)
    tab2Task2Bkg:setContentSize(CCSizeMake(G_SW,G_is5x(310,270)))
    tab2Task2Bkg:setVisible(true)
    tab2Task2Bkg:setAnchorPoint(ccp(0,1))
    tab2Task2Bkg:setPosition(self.task2BkgPos[1],self.task2BkgPos[2])
    self.bgLayer:addChild(tab2Task2Bkg,2)

    self:initFlexibleUI()
    
end

function acJscs2Tab2:initFlexibleUI()
    local vo=acJscs2VoApi:getAcVo()

    self.UIBkg = CCNode:create()
    self.UIBkg:setContentSize(CCSizeMake(G_SW,G_SH-150))
    self.UIBkg:setAnchorPoint(ccp(1,1))
    self.UIBkg:setPosition(G_SW,G_SH-150)--150
    self.bgLayer:addChild(self.UIBkg,2)

    --任务1 领取次数 领取按钮 进度条 
    local curNum = vo.task[1][1][1]
    local rewardCount = vo.task[1][1][2]
    local canRewardNum = math.floor((curNum - rewardCount * vo.acCfg.taskList[1][1].value)/vo.acCfg.taskList[1][1].value)
    if canRewardNum < 0 then
        canRewardNum = 0
    end
    if canRewardNum ~= 0 then
        G_addLb(self.UIBkg,ccp(G_SW/2,self.task1BkgPos[2]-G_is5x(150,110)),getlocal("ac_beerfestival_lab3",{canRewardNum}),G_getLS(20,16),{anchorCcp=ccp(0.5,1)})
    end

    local btnPic = "BtnRecharge.png"
    local btnDownPic = "BtnRecharge_Down.png"
    local btnStr = getlocal("daily_scene_get")
    local task1CanReward = true
    if canRewardNum == 0 then
        btnPic = "BigBtnGreen.png"
        btnDownPic = "BigBtnGreen_Down.png"
        btnStr = getlocal("activity_heartOfIron_goto")
        task1CanReward = false
    end
    local function task1Btn()
        if canRewardNum == 0 then
            self.parent:tabClick(0)
        else
            --领取奖励
            local t = 1
            local i = 1
            local function realSwitchSubTab(fn,data)
                local ret,sData=base:checkServerData(data)
                if ret==true and sData.data.jscs2 then
                    acJscs2VoApi:updateData(sData.data.jscs2) 
                    FormatItem2(sData.data.jscs2.reward, true, true)
                    self.parent:update()
                end
            end
            socketHelper:jscs2_task(t,i,realSwitchSubTab)
            G_dadian2("ac_jscs2_task_"..t,i)
        end
    end
    local btn1 = G_addBtn(self.UIBkg, self.layerNum, ccp(G_SW/2,self.task1BkgPos[2]-G_is5x(180,140)), btnStr, btnPic, btnDownPic, task1Btn, {anchorCcp=ccp(0.5,1), touchNum=1}) 
    G_addRedPointSp(btn1)
    if task1CanReward == false then
        G_removeRedPointSp(btn1)
    end

    AddProgramTimer(self.UIBkg, ccp(G_SW/2, self.task1BkgPos[2]-G_is5x(280,240)), 121, 122, " ", "ac_jscs2_Tab1_probg.png", "ac_jscs2_Tab1_pro.png", 123, 1.46,nil,nil,nil, self.layerNum)
    local timerSprite = tolua.cast(self.UIBkg:getChildByTag(121), "CCProgressTimer")
    timerSprite:setPercentage((curNum - rewardCount * vo.acCfg.taskList[1][1].value)/vo.acCfg.taskList[1][1].value * 100)
    local pro1lb = G_addLb(timerSprite,ccp(0, 15),getlocal("ac_qgjz_lb15",{(curNum - rewardCount * vo.acCfg.taskList[1][1].value),vo.acCfg.taskList[1][1].value}),G_getLS(20,16), {fColor=G_attributeColor, anchorCcp=ccp(0,0)})
    pro1lb:setScaleX(0.68)

    --任务2 任务描述 可领取奖励 领取按钮 进度条
    local curNum2 = vo.task[1][1][1]
    if curNum2 > vo.acCfg.taskList[2][7].value then
        curNum2 = vo.acCfg.taskList[2][7].value
    end
    local canRewardMin = 7--从1开始 为任务的index
    local canRewardMax = 7--可达成的任务目标 最大为7
    local canGetReward = true
    local btnable = false
    for k, v in pairs(vo.task[2]) do
        if v[2] == 0 then
            btnable = true
            canRewardMin = k
            break
        end
    end
    for k, v in pairs(vo.acCfg.taskList[2]) do
        if curNum2 < v.value then
            canRewardMax = k
            break
        end
    end
    G_addLb(self.UIBkg,ccp(G_SW/2,self.task2BkgPos[2]-10),getlocal("ac_jscs2_lb5",{curNum2 , vo.acCfg.taskList[2][canRewardMin].value}),G_getLS(22,16),{anchorCcp=ccp(0.5,1),fColor=G_tabTitleColorSelected})
    local task2Reward = FormatItem(vo.acCfg.taskList[2][canRewardMin].r,nil,true)
    local itemW = 80
    local itemSpace = 20
    local itemNode2 = CCNode:create()
    itemNode2:setContentSize(CCSizeMake(itemSpace * (#task2Reward + 1) + itemW * (#task2Reward),itemW + 10))
    itemNode2:setAnchorPoint(ccp(0.5,1))
    itemNode2:setPosition(G_SW/2,self.task2BkgPos[2]-10-G_is5x(50,30))--150
    itemNode2:setScale(G_is5x(1,0.8))
    self.UIBkg:addChild(itemNode2,1)
    for k, v in pairs(task2Reward) do
        local itemIcon = G_addItem(itemNode2, self.layerNum, ccp(itemSpace + (itemW + itemSpace)*(k - 1),G_getH(itemNode2)/2), itemW, v, {anchorCcp=ccp(0,0.5), touchNum=1, isShowNum=true,isHideHasNum=true})
        if v.type=="p" then
            G_showPropDetail2(v.key,itemIcon,nil,nil,self.layerNum,nil,0,nil,-(self.layerNum-1)*20-2)--宝箱
        end
    end

    local btn2Pic = "BtnRecharge.png"
    local btn2DownPic = "BtnRecharge_Down.png"
    local btn2Str = getlocal("daily_scene_get")
    local task2CanReward = true
    if canRewardMin == canRewardMax and canRewardMin ~= 7 then --可领取的任务奖励对应未完成的任务 即当前没有可领取的奖励
        btn2Pic = "BigBtnGreen.png"
        btn2DownPic = "BigBtnGreen_Down.png"
        btn2Str = getlocal("activity_heartOfIron_goto")
        task2CanReward = false
    elseif btnable == false then
        btn2Str = getlocal("daily_scene_get")
        task2CanReward = false
    elseif canRewardMin == canRewardMax and canRewardMin == 7 then
        if curNum2 ~= vo.acCfg.taskList[2][7].value then
            btn2Pic = "BigBtnGreen.png"
            btn2DownPic = "BigBtnGreen_Down.png"
            btn2Str = getlocal("activity_heartOfIron_goto")
            task2CanReward = false
        else

        end
    end
    local function task2Btn()
        if canRewardMin == canRewardMax and canRewardMin ~= 7 then
            self.parent:tabClick(0)
        elseif canRewardMin == canRewardMax and canRewardMin == 7 then
            if curNum2 ~= vo.acCfg.taskList[2][7].value then
                self.parent:tabClick(0)
            else
                --领取奖励
                local function realSwitchSubTab(fn,data)
                    local ret,sData=base:checkServerData(data)
                    if ret==true and sData.data.jscs2 then
                        acJscs2VoApi:updateData(sData.data.jscs2) 
                        FormatItem2(sData.data.jscs2.reward, true, true)
                        self.parent:update()
                    end
                end
                socketHelper:jscs2_task(2,canRewardMin,realSwitchSubTab)
                G_dadian2("ac_jscs2_task_2"..canRewardMin,1)
            end
        else
            --领取奖励
            local function realSwitchSubTab(fn,data)
                local ret,sData=base:checkServerData(data)
                if ret==true and sData.data.jscs2 then
                    acJscs2VoApi:updateData(sData.data.jscs2) 
                    FormatItem2(sData.data.jscs2.reward, true, true)
                    self.parent:update()
                end
            end
            socketHelper:jscs2_task(2,canRewardMin,realSwitchSubTab)
            G_dadian2("ac_jscs2_task_2"..canRewardMin,1)
        end
    end
    local btn2 = G_addBtn(self.UIBkg, self.layerNum, ccp(G_SW/2,self.task2BkgPos[2]-G_is5x(160,125)), btn2Str, btn2Pic, btn2DownPic, task2Btn, {anchorCcp=ccp(0.5,1), touchNum=1,enabled=btnable}) 
    G_addRedPointSp(btn2)
    if task2CanReward == false then
        G_removeRedPointSp(btn2)
    end

    AddProgramTimer(self.UIBkg, ccp(G_SW/2, self.task2BkgPos[2]-G_is5x(260,220)), 111, 112, " ", "ac_jscs2_Tab2_task1probg.png", "ac_jscs2_Tab2_task1pro.png", 113, nil,nil,nil,nil, self.layerNum)
    local timerSprite2 = tolua.cast(self.UIBkg:getChildByTag(111), "CCProgressTimer")
    local posXTb = {60,120,180,255,330,420,530}
    local perTb = {0,60/530,120/530,180/530,255/530,330/530,420/530,530/530}
    timerSprite2:setPosition(ccp(G_SW/2 - 7, self.task2BkgPos[2]-G_is5x(260,220)))
    G_addLb(timerSprite2,ccp(5,0),0,G_getLS(20,16), {fColor=G_attributeColor, anchorCcp=ccp(0.5,1)})
    for k, v in pairs(vo.acCfg.taskList[2]) do
        G_addLb(timerSprite2,ccp(posXTb[k],0),v.value,G_getLS(20,16), {fColor=G_attributeColor, anchorCcp=ccp(0.5,1)})
        if k == 7 then
            G_addSp(timerSprite2, ccp(posXTb[k], -20), vo.acCfg.showPic, {scale=1, anchorCcp=ccp(0.5,0)})
        end
    end
    local calValue = 0
    if canRewardMax ~= 1 then
        calValue = vo.acCfg.taskList[2][canRewardMax - 1].value
    end
    timerSprite2:setPercentage((curNum2-calValue)/(vo.acCfg.taskList[2][canRewardMax].value-calValue)*(perTb[canRewardMax+1]-perTb[canRewardMax])*100 + perTb[canRewardMax] * 100)


    self.tab2CanReward = task2CanReward or task1CanReward
    self.parent:resetRed(2,true)
    if task1CanReward == false and task2CanReward == false then
        self.parent:resetRed(2,false)
    end
end

function acJscs2Tab2:updateUI()
    if tolua.cast(self.bgLayer, "CCLayer") == nil then
        do return end
    end
    local vo = acJscs2VoApi:getAcVo()
    if vo ~= nil then
        if activityVoApi:isStart(vo) == false then -- 活动突然结束了并且当前板子还打开着，就要关闭板子
            if self ~= nil then
                self:close()
            end
        elseif self ~= nil then -- 如果数据发生了改变并且当前板子还打开着，就要刷新板子
            if acJscs2Tab2:checkCanRefresh() == true then
                --在此刷新
                self.UIBkg:removeFromParentAndCleanup(true)
                self:initFlexibleUI()
            end
        end
    end
end

function acJscs2Tab2:dispose()
    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer=nil
    end
    spriteController:removeTexture("public/acJscs2/ac_jscs2_Banner.jpg")
end

