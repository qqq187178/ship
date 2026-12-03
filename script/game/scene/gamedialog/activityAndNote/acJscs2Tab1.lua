acJscs2Tab1=commonDialog:new()

function acJscs2Tab1:new()
    local nc={}
    setmetatable(nc, self)
    self.__index=self

    return nc
end 

function acJscs2Tab1:init(layerNum,parent)
    self.bgLayer=CCLayer:create()
    self.layerNum=layerNum
    self.parent=parent

    -- 初始化军装数据
    local function initCallBack()
        if self:checkCanRefresh() == true then
            self:initTableView()
        end
    end
    if base.armyUniformSwitch==1 then
        armyUniformVoApi:requestInit(initCallBack)
    else
        initCallBack()
    end
    return self.bgLayer
end

function acJscs2Tab1:initTableView()
    local vo=acJscs2VoApi:getAcVo()
    self.paramA = vo.set[1]
    self.paramB = vo.set[2]
    --处理审核版替换文字
    local infoLable = "ac_jscs2_info"
    local infoParamTb = {{vo.acCfg.getNums[2]},{nil},{nil},{nil},{nil}}
    if base.harmonyversion==1 then
        local rewardData = G_getShenHeAward("default")
        local reward = FormatItem(rewardData)[1]
        infoLable = "sh_ac_jscs2_info"
        infoParamTb = {{vo.acCfg.getNums[2],reward.name},{nil},{reward.name},{nil},{nil}}
    end
    
    --Banner 活动时间 info 充值按钮
    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    local tab1Banner =CCSprite:create("public/acJscs2/ac_jscs2_Banner.jpg")
    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    tab1Banner:setAnchorPoint(ccp(1,1))
    tab1Banner:setPosition(G_SW,G_SH-155)
    --self.tab2Banner:setScale(G_SW/self.tab2Banner:getContentSize().width)
    self.bgLayer:addChild(tab1Banner)

    local timeLb1,timeLb2 =G_addAcTime(tab1Banner, vo.st, vo.acEt, ccp(G_getW(tab1Banner)/2, G_getH(tab1Banner) - 5), {anchorCcp=ccp(0.5,1), type=1, fsize=22})
    timeLb1:setColor(G_attributeColor)
    timeLb2:setColor(G_attributeColor)
    G_addInfoBtn(tab1Banner, self.layerNum, ccp(G_SW - 5, G_getH(tab1Banner)-5), 5, infoLable,{touchNum=5, scale=1,paramTb=infoParamTb,anchorCcp=ccp(1,1)})

    local function gotoRecharge()
        vipVoApi:showRechargeDialog(self.layerNum)
        self.parent:close()
    end
    G_addBtn(tab1Banner, self.layerNum, ccp(G_getW(tab1Banner) - 30, 30), getlocal("ac_anniversary2_btn_gocharge"), "ac_common_btn17.png", "ac_common_btn18.png", gotoRecharge, {anchorCcp=ccp(1,0), touchNum=5}) 

    -- 背景图片
    G_addSp(self.bgLayer, ccp(0, 0), "ac_jscs2_bottom.png", {anchorCcp = ccp(0, 0)})
    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    local tab1Bkg =CCSprite:create("public/acJscs2/ac_jscs2_Tab1_bkg.jpg")
    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    tab1Bkg:setAnchorPoint(ccp(0,1))
    tab1Bkg:setPosition(0,G_SH-150-G_getH(tab1Banner))
    --self.tab2Banner:setScale(G_SW/self.tab2Banner:getContentSize().width)
    self.bgLayer:addChild(tab1Bkg,2)
    

    -- 一些文字描述
    local descBg = G_addSp(tab1Bkg, ccp(G_getW(tab1Bkg)/2, G_getH(tab1Bkg)-115), "ac_jscs2_Tab1_UPbkg.png", {anchorCcp = ccp(0.5, 0.5)})
    G_addLb(descBg, ccp(G_getW(descBg)/2, G_getH(descBg)/2), getlocal("ac_jscs2_lb3",{getlocal("ac_jscs_itemDesc"..vo.acCfg.upType)}), G_getLS(26,18), {anchorCcp=ccp(0.5, 0.5), fColor=ccc3(234,154,102)})
    G_addWrapLb(tab1Bkg, ccp(G_getW(tab1Bkg)/2, G_getH(tab1Bkg)-80), getlocal("ac_jscs2_lb6"), G_getLS(20,16),G_SW - 180, {anchorCcp=ccp(0.5, 0), fColor=G_PropertyColor23})

    --奖池预览
    local function showPreviewSD()
        local function showDialog()
            local td = acJscs2DisplaySD:new()
            local rewardTb = FormatItem(vo.acCfg.pool, nil, true)
            td:init(self.layerNum+1, self.bgLayer, rewardTb)
        end
        showDialog()
    end
    G_addBtn(tab1Bkg, self.layerNum+1, ccp(G_SW - 20,G_getH(tab1Bkg)-80), nil, "ac_jscs2_reward.png", "ac_jscs2_reward.png", showPreviewSD, {anchorCcp=ccp(1,0), touchNum=1, scale=1}) 

    --历史记录
    local function showHistorySD()
        local function showDialog(data)
            local td = acJscs2LogDialog:new()
            td:init(self.layerNum+1, self.bgLayer, data)
        end
        
        local function requestCallBack(fn, data)
            local log = {}
            local ret, sData = base:checkServerData(data)
            if ret == true then
                if sData.data.report then
                    log = sData.data.report
                end
                showDialog(log)
            end
        end
        socketHelper:jscs2_log(requestCallBack)
    end
    G_addBtn(tab1Bkg, self.layerNum+1, ccp(20,G_getH(tab1Bkg)-80), nil, "ac_jscs2_log.png", "ac_jscs2_log.png", showHistorySD, {anchorCcp=ccp(0,0), touchNum=1, scale=1}) 


    G_addSp(tab1Bkg, ccp(G_SW/2, 150), "ac_jscs2_Tab1_bottom.png", {anchorCcp = ccp(0.5, 1)})
    if base.harmonyversion==1 then
        local rewardData = G_getShenHeAward("default")
        local reward = FormatItem(rewardData)[1]
        G_addLb(tab1Bkg, ccp(G_SW/2, G_is5x(160,190)), getlocal("sh_ac_jscs2_lb1",{reward.name}), G_getLS(20,16), {anchorCcp=ccp(0.5, 0.5)})
    end

    self:initFlexibleUI()
end

function acJscs2Tab1:initFlexibleUI()--将需要刷新的UI放在这里
    local vo=acJscs2VoApi:getAcVo()
    local itemP1Num = FormatItem(vo.acCfg.exchangeProp)[1]
    itemP1Num.num = vo.jscs2_p1

    self.selectMul = false
    self.UIBkg = CCNode:create()
    self.UIBkg:setContentSize(CCSizeMake(G_SW,G_SH-150))
    self.UIBkg:setAnchorPoint(ccp(1,1))
    self.UIBkg:setPosition(G_SW,G_SH-150)--150
    self.bgLayer:addChild(self.UIBkg,2)

    G_addWrapLb(self.UIBkg,ccp(15, G_getH(self.UIBkg)-190),getlocal("ac_jscs2_lb1"),G_getLS(20,16), G_SW - 200, {fColor=G_PropertyColor23, anchorCcp=ccp(0,1)})
    G_addLb(self.UIBkg,ccp(G_SW - G_getLS(80,130), G_getH(self.UIBkg)-165),getlocal("ac_hhjj_lb7",{vo.gems}),G_getLS(20,16), {fColor=G_attributeColor, anchorCcp=ccp(0.5,0)})

    --领取按钮
    local function getArmyUni()
        local function sendUniMessage(paramA,paramB,data)
            if data ~= nil then
                self:displayReward(data)
            end
            self.paramA = paramA
            self.paramB = paramB
            self:updateUI()
        end
        local function showDialog()
            local td = acJscs2SelectSD:new()
            td:init(self.layerNum+1, self.bgLayer,sendUniMessage,self.paramA,self.paramB)
        end
        showDialog()
    end
    local rewardBtn = G_addBtn(self.UIBkg, self.layerNum+1, ccp(G_SW/2,G_getH(self.UIBkg)-570), nil, "jscs2_bigBtn.png", "jscs2_bigBtn.png", getArmyUni, {anchorCcp=ccp(0.5,0), touchNum=1, scale=1}) 
    G_addSp(rewardBtn, ccp(5, G_getH(rewardBtn)-5), "ac_jscs2_btnRefresh.png", {scale = 6/6, anchorCcp=ccp(0.5,0.5)})
    if self.paramA == 1 and self.paramB == 1 then
        G_addSp(rewardBtn, ccp(G_getW(rewardBtn)/2, G_getH(rewardBtn)/2), "ac_jscs2_select_BQ.png", {scale = 1, anchorCcp=ccp(0.5,0.5)})
    end
    if self.paramA == 1 and self.paramB ~= 1 then
        G_addSp(rewardBtn, ccp(G_getW(rewardBtn)/4, G_getH(rewardBtn)/2), "aum_posBg1.png", {scale = 0.58, anchorCcp=ccp(0.5,0.5)})
        G_addSp(rewardBtn, ccp(G_getW(rewardBtn)/4, G_getH(rewardBtn)/2), "ac_jscs2_select_Q.png", {scale = 0.58, anchorCcp=ccp(0.5,0.5)})
    elseif vo.acCfg.choiceList[1][self.paramA].value == 7 and self.paramA ~= 1 then
        G_addSp(rewardBtn, ccp(G_getW(rewardBtn)/4+20, G_getH(rewardBtn)/2), "aum_posBg2.png", {scale = 0.7, anchorCcp=ccp(0.5,0.5)})
        G_addSp(rewardBtn, ccp(G_getW(rewardBtn)/4+20, G_getH(rewardBtn)/2), "aum_posIcon_7.png", {scale = 0.7, anchorCcp=ccp(0.5,0.5)})
    elseif self.paramA ~= 1 then
        G_addSp(rewardBtn, ccp(G_getW(rewardBtn)/4, G_getH(rewardBtn)/2), "aum_posBg1.png", {scale = 0.58, anchorCcp=ccp(0.5,0.5)})
        G_addSp(rewardBtn, ccp(G_getW(rewardBtn)/4, G_getH(rewardBtn)/2), "aum_posIcon_"..vo.acCfg.choiceList[1][self.paramA].value..".png", {scale = 0.7, anchorCcp=ccp(0.5,0.5)})
    end
    if self.paramB == 1 and self.paramA ~= 1 then
        G_addSp(rewardBtn, ccp(G_getW(rewardBtn)*3/4, G_getH(rewardBtn)/2), "ac_jscs2_select_itembkg.png", {scale = 0.7, anchorCcp=ccp(0.5,0.5)})
        G_addSp(rewardBtn, ccp(G_getW(rewardBtn)*3/4, G_getH(rewardBtn)/2), "ac_jscs2_select_YQ.png", {scale = 0.7, anchorCcp=ccp(0.5,0.5)})
    elseif self.paramB ~= 1 then
        G_addSp(rewardBtn, ccp(G_getW(rewardBtn)*3/4, G_getH(rewardBtn)/2), "ac_jscs2_select_itembkg.png", {scale = 0.7, anchorCcp=ccp(0.5,0.5)})
        G_addSp(rewardBtn, ccp(G_getW(rewardBtn)*3/4, G_getH(rewardBtn)/2), "aum_suitIcon_"..vo.acCfg.choiceList[2][self.paramB].value..".png", {scale = 0.7, anchorCcp=ccp(0.5,0.5)})
    end

    --两个进度条
    local task1CurNum = vo.gems
    local task1TotalNum = vo.acCfg.chargeList[#vo.acCfg.chargeList].value
    AddProgramTimer(self.UIBkg, ccp(215, G_getH(self.UIBkg)-150), 101, 102, " ", "ac_jscs2_Tab2_task2probg.png", "ac_jscs2_Tab2_task2pro.png", 103, nil,nil,nil,nil, self.layerNum)
    local timerSprite = tolua.cast(self.UIBkg:getChildByTag(101), "CCProgressTimer")
    local timerSpriteBg = tolua.cast(self.UIBkg:getChildByTag(103), "CCProgressTimer")
    timerSprite:setPercentage(task1CurNum/task1TotalNum * 100)
    timerSprite:setScale(0.9)
    timerSpriteBg:setScale(0.9)
    local posXTb = {5,80,167,265,400}--fireLand_bloodNum
    local perTb = {0,80/400,167/400,265/400,400/400}
    for k, v in pairs(vo.acCfg.chargeList) do
        G_addLb(timerSprite,ccp(posXTb[k],15),getlocal("fireLand_bloodNum",{v.rate}),G_getLS(20,16), {fColor=G_attributeColor, anchorCcp=ccp(0.5,0)})
        G_addLb(timerSprite,ccp(posXTb[k],0),v.value,G_getLS(20,16), {fColor=G_attributeColor, anchorCcp=ccp(0.5,1)})
        if k == 1 then
            --G_addSp(timerSprite, ccp(posXTb[k]-20,20), "acJscs2_icon_p1.png", {scale=0.8, anchorCcp=ccp(0,0)})
            G_addItem(timerSprite,self.layerNum,ccp(posXTb[k]-20,20),60,itemP1Num,{anchorCcp=ccp(0,0)})
        end
    end
    local canRewardMax = 5
    local haveNext = false
    for k, v in pairs(vo.acCfg.chargeList) do
        if task1CurNum < v.value then
            canRewardMax = k
            haveNext = true
            break
        end
    end
    local calValue = 0
    if canRewardMax ~= 1 then
        calValue = vo.acCfg.chargeList[canRewardMax - 1].value
    end
    timerSprite:setPercentage((task1CurNum-calValue)/(vo.acCfg.chargeList[canRewardMax].value-calValue)*(perTb[canRewardMax]-perTb[canRewardMax-1])*100 + perTb[canRewardMax-1] * 100)

    local task2CurNum = vo.jscs2_p1
    local task2TotalNum = vo.acCfg.baseMaxValue
    for k, v in pairs(vo.acCfg.choiceList[1]) do
        if v.index == self.paramA then
            task2TotalNum = task2TotalNum + v.addValue
        end
    end
    for k, v in pairs(vo.acCfg.choiceList[2]) do
        if v.index == self.paramB then
            task2TotalNum = task2TotalNum + v.addValue
        end
    end
    local numBg = LuaCCScale9Sprite:createWithSpriteFrameName("ac_jscs2_Tab1_numbkg.png",CCRect(5, 5, 5, 5),function()end)
    numBg:setContentSize(CCSizeMake(32*5,29))
    numBg:setVisible(true)
    numBg:setAnchorPoint(ccp(0.5,0.5))
    numBg:setPosition(G_SW/2, G_getH(self.UIBkg)-510-G_getH(rewardBtn))
    self.UIBkg:addChild(numBg)
    --local numBg = G_addSp(self.UIBkg, ccp(G_SW/2, G_getH(self.UIBkg)-510-G_getH(rewardBtn)), "ac_jscs2_Tab1_numbkg.png", {anchorCcp = ccp(0.5, 0.5),scaleX = 5})
    G_addLb(self.UIBkg,ccp(G_SW/2, G_getH(self.UIBkg)-510-G_getH(rewardBtn)),getlocal("ac_qgjz_lb15",{task2CurNum,task2TotalNum}),G_getLS(20,16), {fColor=G_attributeColor, anchorCcp=ccp(0.5,0.5)})
    AddProgramTimer(self.UIBkg, ccp(G_SW/2, G_getH(self.UIBkg)-530-20-G_getH(rewardBtn)), 105, 106, " ", "ac_jscs2_Tab1_probg.png", "ac_jscs2_Tab1_pro.png", 107, nil,nil,nil,nil, self.layerNum)
    local timerSprite2 = tolua.cast(self.UIBkg:getChildByTag(105), "CCProgressTimer")
    timerSprite2:setPercentage(task2CurNum/task2TotalNum * 100)
    --G_addSp(self.UIBkg, ccp(G_SW/2 - G_getW(numBg) - 20,G_getH(self.UIBkg)-510-G_getH(rewardBtn)), "acJscs2_icon_p1.png", {scale=1, anchorCcp=ccp(1,0.5)})
    G_addItem(self.UIBkg,self.layerNum,ccp(G_SW/2 - 32 - 20,G_getH(self.UIBkg)-510-G_getH(rewardBtn)),100,itemP1Num,{anchorCcp=ccp(1,0.5)})
    G_addRedPointSp(rewardBtn)
    if task2CurNum < task2TotalNum then
        G_removeRedPointSp(rewardBtn)
    end

    --两个抽奖按钮及其消耗 
    local lItem = FormatItem(vo.acCfg.drawProp,nil,true)[1]
    local lNum = armyUniformVoApi:getPropList(lItem.key)
    local notFree = false
    local useItem = false
    local mulUseItem = false
    if vo.f >= vo.acCfg.dailyFree then
        notFree = true
    end
    if lNum > 0 and lNum < 10 then
        useItem = true
    elseif lNum >= 10 then
        useItem = true
        mulUseItem = true
    end
    local function lotterySure(mul,item)
        local n = 1
        if mul == true then
            n = vo.acCfg.mulNums
        end
        local cost = vo.acCfg.cost * n

        local function realSwitchSubTab(fn,data)
            local ret,sData=base:checkServerData(data)
            if ret==true and sData.data.jscs2 then
                acJscs2VoApi:updateData(sData.data.jscs2) 
                local rewardData = sData.data.jscs2.reward.aum
                local rewardNumData = sData.data.jscs2.reward.num
                if notFree == true and item == false then--
                    local playerGem=playerVoApi:getGems()
                    playerGem=playerGem - cost
                    playerVoApi:setGems(playerGem)
                    G_dadian2("ac_jscs2_lottery_"..n,1)
                end
                if base.harmonyversion==1 and sData.data.jscs2 and sData.data.jscs2.hReward then
                    self.addReward=FormatItem(sData.data.jscs2.hReward[1])[1]
                    local rd=self.addReward
                    G_addPlayerAward(rd.type,rd.key,rd.id,rd.num,nil,true)
                end
                self:displayReward(rewardData, rewardNumData,haveNext,canRewardMax)
                self.parent:update()
            end
        end

        local function buyGems()
            if G_checkClickEnable()==false then
                do
                    return
                end
            end
            vipVoApi:showRechargeDialog(self.layerNum+1)
        end

        local function touchBuy()
            --打点
            socketHelper:jscs2_lottery(n,realSwitchSubTab)
        end

        if notFree == false then
            socketHelper:jscs2_lottery(n,realSwitchSubTab)
        else
            if item == false then
                if playerVo.gems<cost then
                    local num=cost-playerVo.gems
                    local smallD=smallDialog:new()
                    smallD:initSureAndCancle("PanelHeaderPopup.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),buyGems,getlocal("dialog_title_prompt"),getlocal("gemNotEnough",{tonumber(cost),playerVo.gems,num}),nil,self.layerNum+1)
                elseif tonumber(cost) > 0 then
                    local smallD=smallDialog:new()
                    smallD:initSureAndCancle("PanelHeaderPopup.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),touchBuy,getlocal("dialog_title_prompt"),self:getTipStr(),nil,self.layerNum+1)
                end
            else
                touchBuy()
            end
        end
    end
    local function lotteryBtn1()
        self.selectMul = false
        lotterySure(false,useItem)
    end
    local function lotteryBtn2()
        self.selectMul = true
        lotterySure(true,mulUseItem)
    end
    local btn1Str = getlocal("activity_refitplan_chou_one")
    local btn10Str = getlocal("ten_roulette_btn")
    if base.harmonyversion==1 then
        btn1Str = getlocal("ac_wqyf_btn1")
        btn10Str = getlocal("ac_wqyf_btn2")
    end
    local l1Btn = G_addBtn(self.UIBkg, self.layerNum, ccp(G_is5x(100,20), G_getH(self.UIBkg)-G_is5x(850,730)),btn1Str, "BtnOkSmall.png", "BtnOkSmall_Down.png" ,lotteryBtn1, {anchorCcp=ccp(0,1), touchNum=5}) 
    local l10Btn = G_addBtn(self.UIBkg, self.layerNum, ccp(G_is5x(G_SW - 100,G_SW - 20), G_getH(self.UIBkg)-G_is5x(850,730)),btn10Str, "BtnRechargeSmall.png", "BtnRechargeSmall_Down.png" ,lotteryBtn2, {anchorCcp=ccp(1,1), touchNum=5, enabled=notFree}) 

    G_addRedPointSp(l1Btn)
    if notFree == true then
        G_removeRedPointSp(l1Btn)
    end

    local lb1Str = getlocal("alliance_email_content93",{vo.acCfg.cost})
    local lb10Str = getlocal("alliance_email_content93",{vo.acCfg.cost * vo.acCfg.mulNums})
    
    if useItem == true then
        G_addItem(l1Btn,self.layerNum,ccp(30,90),33,lItem,{anchorCcp=ccp(0,0.5)})
        lb1Str = getlocal("alliance_email_content93",{1})
    else
        G_addSp(l1Btn,ccp(30,90),"IconGold.png",{anchorCcp=ccp(0,0.5)})
    end
    if mulUseItem == true then
        G_addItem(l10Btn,self.layerNum,ccp(30,90),33,lItem,{anchorCcp=ccp(0,0.5)})
        lb10Str = getlocal("alliance_email_content93",{vo.acCfg.mulNums})
    else
        G_addSp(l10Btn,ccp(30,90),"IconGold.png",{anchorCcp=ccp(0,0.5)})
    end
    if notFree == false then
        lb1Str = getlocal("daily_lotto_tip_2")
    end
    G_addLb(l1Btn, ccp(70, 90), lb1Str, G_getLS(20,16) ,{anchorCcp=ccp(0,0.5)}) 
    G_addLb(l10Btn, ccp(70, 90), lb10Str, G_getLS(20,16) ,{anchorCcp=ccp(0,0.5)}) 

    self.parent:resetRed(1,true)
    if notFree == true and task2CurNum < task2TotalNum then
        self.parent:resetRed(1,false)
    end

end

function acJscs2Tab1:updateUI()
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
            if acJscs2Tab1:checkCanRefresh() == true and self.UIBkg then
                --在此刷新
                self.UIBkg:removeFromParentAndCleanup(true)
                self:initFlexibleUI()
            end
        end
    end
end

function acJscs2Tab1:dispose()
    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer=nil
    end

    spriteController:removeTexture("public/acJscs2/ac_jscs2_Banner.jpg")
    spriteController:removeTexture("public/acJscs2/ac_jscs2_Tab1_bkg.jpg")
end

function acJscs2Tab1:getTipStr()
    local vo=acJscs2VoApi:getAcVo()
    local cost = vo.acCfg.cost
    local mulnum=1
    if self.selectMul == true then
      cost = cost * vo.acCfg.mulNums
      mulnum = vo.acCfg.mulNums
    else
      cost = vo.acCfg.cost
    end
    local tipStr=getlocal("activity_slotMachine_getTip",{cost})
    
    if base.harmonyversion==1 then
      
      tipStr=getlocal("sh_ac_nsx_c1_tip2",{cost,mulnum})
    end
    return tipStr
end

-- 第一个页签的抽奖结果展示
function acJscs2Tab1:displayReward(reward,rewardNum,haveNext,canRewardMax)

    if self.effectLayer then
        do return end
    end

    local vo = acJscs2VoApi:getAcVo()
            
    
    local lotteryNum = SizeOfTable(reward)
    
    self.effectLayer = LuaCCScale9Sprite:createWithSpriteFrameName("new_content_black.png", CCRect(9, 9, 2, 2), function()end)
    self.effectLayer:setContentSize(CCSizeMake(G_VisibleSizeWidth, G_VisibleSizeHeight))
    self.effectLayer:setAnchorPoint(ccp(0.5, 0))
    self.effectLayer:setPosition(G_VisibleSizeWidth / 2, 0)
    self.effectLayer:setOpacity(0)
    self.effectLayer:setTouchPriority(-(self.layerNum - 1) * 20 - 5)
    self.bgLayer:addChild(self.effectLayer, 13)
    
    local effectSp = CCSprite:createWithSpriteFrameName("aum_lotteryAc_1_1.png")
    effectSp:setAnchorPoint(ccp(0.5, 0.5))
    effectSp:setPosition(self.effectLayer:getContentSize().width / 2, G_SH - 780)
    self.effectLayer:addChild(effectSp)
    effectSp:setScale(2)
    G_setBlendFunc(effectSp, GL_SRC_ALPHA, GL_ONE)
    
    local animate = G_getImageSequenceAnimate("aum_lotteryAc_1_", 1, 15, 1 / 15)
    local function effectEndHandler()
        self.effectLayer:removeFromParentAndCleanup(true)
        self.effectLayer = nil
    end
    local effectEndFunc = CCCallFunc:create(effectEndHandler)
    local fadeOut = CCFadeOut:create(0.1)
    local seq = G_getActionSequence({animate, effectEndFunc, fadeOut})
    effectSp:runAction(seq)
    
    local function clickRewardLayer()
        if self.showRewardEndFlag == true and self.rewardLayer then
            self.rewardLayer:removeFromParentAndCleanup(true)
            self.rewardLayer = nil
        end
    end
    self.showRewardEndFlag = false
    self.rewardLayer = LuaCCScale9Sprite:createWithSpriteFrameName("new_content_black.png", CCRect(9, 9, 2, 2), clickRewardLayer)
    self.rewardLayer:setContentSize(CCSizeMake(G_VisibleSizeWidth, G_VisibleSizeHeight))
    self.rewardLayer:setAnchorPoint(ccp(0.5, 0.5))
    self.rewardLayer:setPosition(G_VisibleSizeWidth / 2, G_VisibleSizeHeight / 2)
    self.rewardLayer:setOpacity(0)
    self.rewardLayer:setTouchPriority(-(self.layerNum + 1) * 20 - 8)
    self.bgLayer:addChild(self.rewardLayer, 6)
    
    local heiseSp = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png", CCRect(9, 9, 2, 2), function()end)
    heiseSp:setContentSize(CCSizeMake(G_VisibleSizeWidth, G_VisibleSizeHeight))
    heiseSp:setAnchorPoint(ccp(0.5, 0.5))
    heiseSp:setPosition(G_VisibleSizeWidth / 2, G_VisibleSizeHeight / 2)
    heiseSp:setOpacity(0)
    self.rewardLayer:addChild(heiseSp, 1)
    
    local oneRowNum = 3
    local cellWidth = (G_VisibleSizeWidth - 40) / oneRowNum
    local iconSpList = {}
    local lightSpList = {}
    for k, v in pairs(reward) do
        local uniformVo = armyUniformVoApi:getUniformVo(v)
        local iconSp = armyUniformVoApi:getIconSp(uniformVo, {layerNum = self.layerNum + 1, showType = 0, bg = 1})
        iconSp:setAnchorPoint(ccp(0.5, 0.5))
        iconSp:setTouchPriority(-(self.layerNum - 1) * 20 - 6)
        self.rewardLayer:addChild(iconSp, 2)
        iconSp:setScale(0)
        if lotteryNum == 1 then
            iconSp:setPosition(getCenterPoint(self.rewardLayer))
        else
            iconSp:setPosition(k == 10 and G_VisibleSizeWidth / 2 or (20 + cellWidth / 2 + ((k - 1) % oneRowNum) * cellWidth), G_VisibleSizeHeight / 2 + 200 - (math.floor((k - 1) / oneRowNum) * 150))
        end
        table.insert(iconSpList, iconSp)
        
        local uniformCfg = armyUniformVoApi:getUniformCfg(uniformVo.key)
        if uniformCfg and uniformCfg.quality then
            local lightSp = CCSprite:createWithSpriteFrameName("adj_effect_light" .. (uniformCfg.quality + 1) .. ".png")
            lightSp:setAnchorPoint(ccp(0.5, 0.5))
            lightSp:setPosition(iconSp:getPositionX(), iconSp:getPositionY())
            lightSp:setVisible(false)
            self.rewardLayer:addChild(lightSp, 4)
            G_setBlendFunc(lightSp,GL_SRC_ALPHA, GL_ONE)
            lightSpList[k] = lightSp
            iconSp.childList = {}
            
            if (uniformCfg.quality + 1) == 5 then
                local xuanzhuan1Sp = CCSprite:createWithSpriteFrameName("adj_effect_xuanzhuan1.png")
                xuanzhuan1Sp:setAnchorPoint(ccp(0.5, 0.5))
                xuanzhuan1Sp:setPosition(iconSp:getPositionX(), iconSp:getPositionY())
                xuanzhuan1Sp:setVisible(false)
                self.rewardLayer:addChild(xuanzhuan1Sp, 1)
                table.insert(iconSp.childList, xuanzhuan1Sp)
                
                local xuanzhuan1Rotate = CCRotateBy:create(1, 90)
                local xuanzhuan1Repeat = CCRepeatForever:create(xuanzhuan1Rotate)
                xuanzhuan1Sp:runAction(xuanzhuan1Repeat)
                
                local xuanzhuan2Sp = CCSprite:createWithSpriteFrameName("adj_effect_xuanzhuan2.png")
                xuanzhuan2Sp:setAnchorPoint(ccp(0.5, 0.5))
                xuanzhuan2Sp:setPosition(iconSp:getPositionX(), iconSp:getPositionY())
                xuanzhuan2Sp:setVisible(false)
                self.rewardLayer:addChild(xuanzhuan2Sp, 1)
                table.insert(iconSp.childList, xuanzhuan2Sp)
                
                local xuanzhuan2Rotate = CCRotateBy:create(1, -90)
                local xuanzhuan2Repeat = CCRepeatForever:create(xuanzhuan2Rotate)
                xuanzhuan2Sp:runAction(xuanzhuan2Repeat)
            end
        end
    end
    
    local heiDelayTime = CCDelayTime:create(0.73)
    local heiFadeIn = CCFadeIn:create(0.2)
    local heiSeq = G_getActionSequence({heiDelayTime, heiFadeIn})
    heiseSp:runAction(heiSeq)
    
    local function addNumLb()
        local totalNum = 0
        for k, v in pairs(rewardNum) do
            local lbParam0 = v / vo.acCfg.chargeList[canRewardMax-1].rate
            local lbParam1 = v-(v / vo.acCfg.chargeList[canRewardMax-1].rate)
            if haveNext == true then
                
            else
                lbParam0 = v / vo.acCfg.chargeList[canRewardMax].rate
                lbParam1 = v-lbParam0
            end
            local iconLb = G_addLb(self.rewardLayer, ccp(0,0), "+"..v, G_getLS(20,16), {anchorCcp=ccp(0.5,0.5)})
            if lotteryNum == 1 then
                iconLb:setPosition(G_getW(self.rewardLayer)/2,G_getH(self.rewardLayer)/2-70)
                G_addSp(self.rewardLayer,ccp(G_getW(self.rewardLayer)/2-50,G_getH(self.rewardLayer)/2-70),"acJscs2_icon_p1.png",{anchorCcp=ccp(0.5,0.5),scale=0.6})
                totalNum = v
            else
                iconLb:setPosition(k == 10 and G_VisibleSizeWidth / 2 or (20 + cellWidth / 2 + ((k - 1) % oneRowNum) * cellWidth), G_VisibleSizeHeight / 2 + 200 - (math.floor((k - 1) / oneRowNum) * 150) - 70)
                G_addSp(self.rewardLayer,ccp(k == 10 and G_VisibleSizeWidth / 2 - 50 or (20 + cellWidth / 2 + ((k - 1) % oneRowNum) * cellWidth) - 50, G_VisibleSizeHeight / 2 + 200 - (math.floor((k - 1) / oneRowNum) * 150) - 70),"acJscs2_icon_p1.png",{anchorCcp=ccp(0.5,0.5),scale=0.6})
                totalNum = v + totalNum
            end
        end
        local xparam0 = totalNum / vo.acCfg.chargeList[canRewardMax-1].rate
        local xparam1 = totalNum - xparam0
        local xparam2 = vo.acCfg.chargeList[canRewardMax].value - vo.gems
        local xparam3 = xparam0 * (vo.acCfg.chargeList[canRewardMax].rate-vo.acCfg.chargeList[canRewardMax - 1].rate)
        if haveNext == true then
            --G_addLb(self.rewardLayer, ccp(G_getW(self.rewardLayer)/2,G_getH(self.rewardLayer)-211), getlocal("ac_jscs2_lb11",{totalNum}),G_getLS(22,16),{anchorCcp=ccp(0.5,0),fColor=G_PropertyColor23})
            G_addWrapLb(self.rewardLayer, ccp(G_getW(self.rewardLayer)/2,G_getH(self.rewardLayer)-G_is5x(240,100)), getlocal("ac_jscs2_lb12",{nil,xparam2,vo.get}),G_getLS(22,16), G_SW-100 ,{anchorCcp=ccp(0.5,0.5),fColor=G_PropertyColor23,lbType="center"})
        else
            xparam0 = totalNum / vo.acCfg.chargeList[canRewardMax].rate
            xparam1 = totalNum - xparam0
            --G_addLb(self.rewardLayer, ccp(G_getW(self.rewardLayer)/2,G_getH(self.rewardLayer)-200), getlocal("ac_jscs2_lb11",{totalNum}),G_getLS(22,16),{anchorCcp=ccp(0.5,0.5),fColor=G_PropertyColor23})
        end
    end

    local function rwdHandler3()
        local delayTmp = 0
        local time1, time2 = 0.13, 0.14
        local scale1, scale2, scale3, scale4 = 1.2, 1, 2.4, 2
        for k, v in pairs(iconSpList) do
            local iconDelayTime = CCDelayTime:create(delayTmp)
            local iconScale1 = CCScaleTo:create(time1, scale1, scale1)
            local iconScale2 = CCScaleTo:create(time2, scale2, scale2)
            local acList = {iconDelayTime, iconScale1, iconScale2}
            if k == lotteryNum then
                local function iconShowHandler()
                    self.showRewardEndFlag = true --&&在这里插显示进度增长的函数
                    if rewardNum ~= nil then
                        addNumLb()
                    end
                end
                local iconShowFunc = CCCallFunc:create(iconShowHandler)
                table.insert(acList, iconShowFunc)
            end
            local iconSeq = G_getActionSequence(acList)
            v:runAction(iconSeq)
            delayTmp = delayTmp + 0.13
            
            if lightSpList and lightSpList[k] then
                local lightDelayTime = CCDelayTime:create(delayTmp)
                local function lightShowHandler()
                    if lightSpList and lightSpList[k] then
                        lightSpList[k]:setScale(scale3)
                        lightSpList[k]:setVisible(true)
                    end
                    if v.childList then
                        for kk, vv in pairs(v.childList) do
                            vv:setScale(scale4)
                            vv:setVisible(true)
                        end
                    end
                end
                local lightShowFunc = CCCallFunc:create(lightShowHandler)
                local lightScale2 = CCScaleTo:create(time2, scale4, scale4)
                local lightFade2 = CCFadeTo:create(time2, 0)
                local lightSpawn2 = CCSpawn:createWithTwoActions(lightScale2, lightFade2)
                local lightShowSeq = G_getActionSequence({lightDelayTime, lightShowFunc, lightSpawn2})
                lightSpList[k]:runAction(lightShowSeq)
            end
        end
    end
    local rwdFunc3 = CCCallFunc:create(rwdHandler3)

    local lbY = G_VisibleSizeHeight/2 + 290
    if lotteryNum == 1 then
        lbY = G_getH(self.rewardLayer)/2 + 90
    end

    -- 进度增加的lb
    local lbNode = CCNode:create()
    lbNode:setAnchorPoint(ccp(0.5, 0.5))
    lbNode:setPosition(G_SW/2, lbY)
    self.rewardLayer:addChild(lbNode, 2)

    local function rwdHandler4()
        local delayTmp = 0
        local time1, time2 = 0.13, 0.14
        local scale1, scale2 = 1.2, 1
        local nodeDelayTime = CCDelayTime:create(delayTmp)
        local nodeScale1 = CCScaleTo:create(time1, scale1, scale1)
        local nodeScale2 = CCScaleTo:create(time2, scale2, scale2)
        local acList = {nodeDelayTime, nodeScale1, nodeScale2}
        local iconSeq = G_getActionSequence(acList)
        lbNode:runAction(iconSeq)
    end

    local rwdFunc4 = CCCallFunc:create(rwdHandler4)
    local rwdSeq = G_getActionSequence({CCDelayTime:create(1), rwdFunc3, rwdFunc4})
    self.rewardLayer:runAction(rwdSeq)

end
