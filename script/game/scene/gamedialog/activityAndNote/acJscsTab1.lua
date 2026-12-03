acJscsTab1=commonDialog:new()

function acJscsTab1:new()
    local nc={}
    setmetatable(nc, self)
    self.__index=self

    spriteController:addPlist("public/armyUniform/armyUniformImage3.plist")
    spriteController:addTexture("public/armyUniform/armyUniformImage3.pvr.ccz")

    return nc
end 

function acJscsTab1:init(layerNum,parent)
    self.bgLayer=CCLayer:create()
    self.layerNum=layerNum
    self.parent=parent
     -- 复选框选中状态
    local str = acJscsVoApi:getChecked()
    if str and str=="true" then
        self.checked = true
    else
        self.checked = false
    end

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

function acJscsTab1:initTableView()
    local vo=acJscsVoApi:getAcVo()
    local upType = 0
    if vo and vo.acCfg then
        upType = vo.acCfg.upType
    end
    -- 背景图
    local contentBkg = G_addScale9Sp(self.bgLayer, ccp(G_SW * 0.5, self.parent.contentPosY + 83), "ac_jscs_contentBkg.jpg", CCRect(318, 960, 1, 1), CCSizeMake(636, self.parent.contentPosY + 83), {anchorCcp=ccp(0.5,1)} )

    self.contentBkg = contentBkg
    local contentBkgWidth = G_getW(self.contentBkg)
    local contentBkgHeight = G_getH(self.contentBkg)

    -- tab按钮下的描述
    local descLb = G_addWrapLb(self.bgLayer, ccp(G_getW(self.bgLayer)*0.5, self.parent.contentPosY), getlocal("ac_jscs_lb1"), G_getLS(20,16), G_getW(self.bgLayer) - 20, {anchorCcp=ccp(0.5, 1), lbType="center"})

    -- 概率提升多少倍的描述
    local descBg = G_addSp(contentBkg, ccp(G_getW(contentBkg)/2, G_getH(contentBkg)-115), "ac_jscs_lbBg.png", {anchorCcp = ccp(0.5, 1)})
    local showRate = vo.acCfg.showRate
    local lbNode = CCNode:create()
    lbNode:setAnchorPoint(ccp(0.5,0.5))
    lbNode:setPosition(G_getW(descBg)*0.5, G_getH(descBg)*0.5 + 5)
    lbNode:setRotation(5.5)
    descBg:addChild(lbNode)
    local descLb1 = G_addLb(lbNode, ccp(0, 0), getlocal("ac_jscs_descLb_"..upType), G_getLS(32,22), {anchorCcp=ccp(0, 0.5), fColor=ccc3(234,154,102)})
    local descLb2 = G_addLb(lbNode, ccp(G_getW(descLb1) + 5, 0), getlocal("ac_jscs_lb3", {showRate}), G_getLS(32,22), {anchorCcp=ccp(0, 0.5), fColor=ccc3(254,254,221)})
    local lbWidth = G_getW(descLb1) + 5 + G_getW(descLb2)
    lbNode:setContentSize(CCSizeMake(lbWidth,1))

    -- tableview
    self.tvW = G_SW
    self.tvH = G_getH(contentBkg)
    local function callFun(cell,idx,cellH)
        self:tvHandler(cell,idx,cellH)
    end
    local function callFun2(isMoved)
        self.isMoved = isMoved
    end
    self.tv = G_addTv(contentBkg, ccp(0,0), nil, CCSizeMake(self.tvW, self.tvH), callFun, callFun2, self.tvH, 1, {childNum = 2})
end

function acJscsTab1:tvHandler(cell,idx,cellH)
    local vo = acJscsVoApi:getAcVo()
    local fontSize = G_getLS(20, 18)
    local totalScore = vo.acCfg.maxValue -- 集满一次进度条需要的积分总值
    local curScore = acJscsVoApi:getCurScore() -- 当前实际的积分
    local showScore = math.min(totalScore, curScore) -- 展示的当前积分
    local critPropCfg = acJscsVoApi:getCritPropCfg() -- 金丝道具配置
    local critPropNum = bagVoApi:getItemNumId(critPropCfg.id) -- 金丝道具数量
    local drawPropCfg = acJscsVoApi:getDrawPropCfg() -- 军装抽奖道具配置
    local drawPropNum = armyUniformVoApi:getLotteryPropNum() -- 军装抽奖道具数量
    local hasFree = acJscsVoApi:hasFreeTime()
    local itemCostNum = vo.acCfg.mulNums
    local gemCostOne = vo.acCfg.cost -- 单抽钻石消耗数量
    local gemCostTen = gemCostOne * itemCostNum -- 10连钻石消耗数量
    local haveGems = playerVoApi:getGems() -- 当前钻石数量
    local canGetNum = acJscsVoApi:getCanGetTimes() -- 可领取军装数量
    local hasGotNum = acJscsVoApi:getTimes() -- 可领取军装数量
    local leftNum = canGetNum - hasGotNum -- 剩余可领取军装的数量
    local sy = 18

    -- 图标
    local function showSelect() -- 选择军装类型的弹板
        PlayEffect(audioCfg.mouseClick)
        self:showRewardSelectDialog()
    end
    local bgStr = "ac_jscs_itemBg.png"
    local aumBg = G_addSp(cell, ccp(G_SW/2, cellH-sy-240), bgStr, {anchorCcp = ccp(0.5, 1), layerNum = self.layerNum, callFun = showSelect})

    -- 可领取橙装的数量
    G_addLb(aumBg, ccp(G_getW(aumBg) - 5, 5), getlocal("ac_jscs_lb12", {leftNum}), G_getLS(20, 16), {anchorCcp=ccp(1, 0)})

    -- 积分lb上的一个图标
    local showSp = G_addSp(cell, ccp(504, cellH-sy-565), bgStr, {anchorCcp = ccp(0.5, 0.5), childNum=3})
    showSp:setScale(50/273)
    showSp:setRotation(-10)

    -- 进度标签
    G_addLb(cell, ccp(G_SW/2, cellH-sy-610), showScore.."/"..totalScore, G_getLS(20, 16), {anchorCcp=ccp(0.5, 1), childNum=3})

    -- 进度条
    local proBar = AddProgramTimer(cell,ccp(G_SW/2-2, cellH-sy-587),11,12,nil,"ac_jscs_bar.png", "ac_jscs_bar.png",13,1,1)
    local per = showScore/totalScore * 100
    local timerSpriteLv = cell:getChildByTag(11)
    timerSpriteLv=tolua.cast(timerSpriteLv,"CCProgressTimer")
    timerSpriteLv:setPercentage(per)
    local sp = tolua.cast(cell:getChildByTag(13),"CCSprite")
    if sp then
        sp:setOpacity(0)
    end

    -- 一堆按钮
    local function btnHandler(tag)
        if tag == 103 then -- 记录
            acJscsVoApi:showLog(self.layerNum + 1, self)
        elseif tag == 104 then -- 奖励预览
            acJscsVoApi:showPreviewSD(self.layerNum + 1, self)
        elseif tag == 105 or tag == 106 then -- 抽
            local useProp = 0 -- 是否消耗金丝
            local useCritPropNum = 0 -- 需要消耗的金丝数量
            if self.checked == true then
                useProp = 1
                if tag == 105 and critPropNum >= 1 then
                    useCritPropNum = 1
                elseif tag == 106 and critPropNum >= 1 then
                    useCritPropNum = math.min(itemCostNum, critPropNum)
                end 
            end
            local lotteryNum = 1

            local gemCostNum = gemCostOne
            if tag == 106 then
                lotteryNum = itemCostNum
                gemCostNum = gemCostTen
            end

            -- 有免费次数的话不能10连
            if hasFree and tag == 106 then
                smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("ac_ainlt_lb11"),30)
                do return end
            end

            if hasFree and tag == 105 then
                gemCostNum = 0
            end

            local function lotteryHandler()
                local function lotteryCallBack(sData)
                    if self:checkCanRefresh() == true then
                        local rewardData = sData.data.jscs.reward.aum
                        if rewardData then
                            if hasFree == false and gemCostNum > 0 then
                                playerVoApi:setGems(playerVoApi:getGems() - gemCostNum)
                            end
                            local oldPoint = curScore
                            local newPoint = sData.data.jscs.p
                            self:displayReward(rewardData, oldPoint, newPoint, (self.checked and useCritPropNum > 0))

                            if self.checked == true then -- 消耗金丝
                                bagVoApi:useItemNumId(critPropCfg.id,useCritPropNum)
                            end

                            self:updateUI()
                        end
                        if sData.data.jscs.hReward and sData.data.jscs.hReward[1] then
                            local reward = FormatItem(sData.data.jscs.hReward[1])
                            for k, v in pairs(reward) do
                                G_addPlayerAward(v.type, v.key, v.id, v.num)
                            end
                            G_showRewardTip(reward, true)
                        end

                    end
                end
                acJscsVoApi:lottery(lotteryNum, useProp, lotteryCallBack)
            end
            if hasFree then -- 有免费次数
                lotteryHandler()
            elseif armyUniformVoApi:getLotteryPropNum() >= lotteryNum then -- 道具够
                gemCostNum = 0
                lotteryHandler()
            else -- 花钻石的
                local tipStr = getlocal("ac_jscs_lb7",{drawPropCfg.name, gemCostNum})
                if base.harmonyversion == 1 then
                    tipStr = getlocal("sh_ac_jscs_lb7",{gemCostNum, lotteryNum, lotteryNum})
                end
                G_checkGem(gemCostNum,tipStr,self.layerNum,lotteryHandler)
            end
        end
    end

    local btnMenu = CCMenu:create()
    btnMenu:setPosition(0, 0)
    btnMenu:setTouchPriority(-(self.layerNum - 1) * 20 - 4)
    cell:addChild(btnMenu, 6)
    
    local btnPosY1 = cellH - sy - 315
    -- 抽奖记录
    local lotteryRecordItem = GetButtonItem6("adj_icon_record.png", btnHandler, getlocal("ac_jscs_lb6"), G_getLS(22, 18), 101, 120, 1)
    lotteryRecordItem:setAnchorPoint(ccp(0, 0.5))
    lotteryRecordItem:setPosition(30, btnPosY1)
    btnMenu:addChild(lotteryRecordItem)
    lotteryRecordItem:setTag(103)
    
    -- 奖励预览
    local rewardDisplayItem = GetButtonItem6("adj_icon_book.png", btnHandler, getlocal("ac_ryml_tab1"), G_getLS(22, 18), 101, 120, 1)
    rewardDisplayItem:setAnchorPoint(ccp(1, 0.5))
    rewardDisplayItem:setPosition(self.tvW - 30, btnPosY1)
    btnMenu:addChild(rewardDisplayItem)
    rewardDisplayItem:setTag(104)
    
    local offsetY = G_is5x((1136-960)/2, 0)
    local btnPosY2 = cellH - 740 - offsetY
    -- 抽1次
    local lotteryOneItem = GetButtonItem("alienArms_btnBlue.png", "alienArms_btnBlue_Down.png", "alienArms_btnBlue_Down.png", btnHandler)
    lotteryOneItem:setAnchorPoint(ccp(0.5, 0.5))
    lotteryOneItem:setPosition(G_VisibleSizeWidth / 4, btnPosY2)
    btnMenu:addChild(lotteryOneItem)
    lotteryOneItem:setTag(105)
    
    local oneBtnStr = GetTTFLabelWrap("", G_getLS(22, 16), CCSizeMake(lotteryOneItem:getContentSize().width, 0), kCCTextAlignmentCenter, kCCVerticalTextAlignmentCenter)
    oneBtnStr:setAnchorPoint(ccp(0.5, 0.5))
    oneBtnStr:setPosition(lotteryOneItem:getContentSize().width / 2, lotteryOneItem:getContentSize().height / 2)
    lotteryOneItem:addChild(oneBtnStr)

    local redPointIcon = LuaCCScale9Sprite:createWithSpriteFrameName("NumBg.png",CCRect(17, 17, 1, 1),function()end)
    redPointIcon:setPosition(ccp(lotteryOneItem:getContentSize().width-2,50))
    redPointIcon:setScale(0.8)
    lotteryOneItem:addChild(redPointIcon,1)
    redPointIcon:setVisible(hasFree)

    local costY = G_getH(lotteryOneItem) + 18 -- 文字以及道具图标位置

    -- 单抽奖按钮上面的文字以及道具图标等
    local centerX = G_getW(lotteryOneItem)/2
    -- 钻石图标
    local goldSp = G_addSp(lotteryOneItem, ccp(centerX, costY), "IconGold.png", {anchorCcp=ccp(1, 0.5)})
    -- 钻石数量lb
    local gemCostLb = G_addLb(lotteryOneItem, ccp(centerX, costY), gemCostOne, fontSize, {anchorCcp=ccp(0,0.5)})
    if haveGems < gemCostOne then
        gemCostLb:setColor(G_ColorRed)
    end
    -- 道具数量lb
    local itemCostLb = G_addLb(lotteryOneItem, ccp(centerX, costY), drawPropNum.."/"..(1), fontSize, {anchorCcp=ccp(0, 0.5)})
    if drawPropNum < 1 then
        itemCostLb:setColor(G_ColorRed)
    end
    -- 道具图标
    local itemSp = G_addSp(lotteryOneItem, ccp(centerX, costY), drawPropCfg.pic, {anchorCcp=ccp(1, 0.5), scale = 0.4})

    -- 抽10次
    local tenBtnStr = getlocal("superEquip_getBtnLb", {itemCostNum})
    if base.harmonyversion == 1 then
        tenBtnStr = getlocal("sh_planeSkill__getBtn", {itemCostNum})
    end
    local lotteryTenItem = GetButtonItem("alienArms_btnGold.png", "alienArms_btnGold_Down.png", "alienArms_btnGold_Down.png", btnHandler, 106, tenBtnStr, G_getLS(22, 16))
    lotteryTenItem:setAnchorPoint(ccp(0.5, 0.5))
    lotteryTenItem:setPosition(G_VisibleSizeWidth / 4 * 3, lotteryOneItem:getPositionY())
    btnMenu:addChild(lotteryTenItem)
    lotteryTenItem:setTag(106)
    
    local propNumLb = GetTTFLabelWrap("", G_getLS(20, 16), CCSizeMake(200, 0), kCCTextAlignmentCenter, kCCVerticalTextAlignmentBottom)
    propNumLb:setAnchorPoint(ccp(0.5, 0))
    propNumLb:setPosition(lotteryTenItem:getContentSize().width / 2, lotteryTenItem:getContentSize().height + 5)
    lotteryTenItem:addChild(propNumLb)

    -- 10连抽奖按钮上面的文字以及道具图标等
    local centerX1 = G_getW(lotteryTenItem)/2
    -- 钻石图标
    local goldSp1 = G_addSp(lotteryTenItem, ccp(centerX1, costY), "IconGold.png", {anchorCcp=ccp(1, 0.5)})
    -- 钻石数量lb
    local gemCostLb1 = G_addLb(lotteryTenItem, ccp(centerX1, costY), gemCostTen, fontSize, {anchorCcp=ccp(0,0.5)})
    if haveGems < gemCostTen then
        gemCostLb1:setColor(G_ColorRed)
    end
    -- 道具数量lb
    local itemCostLb1 = G_addLb(lotteryTenItem, ccp(centerX1, costY), drawPropNum.."/"..itemCostNum, fontSize, {anchorCcp=ccp(0,0.5)})
    if drawPropNum < itemCostNum then
        itemCostLb1:setColor(G_ColorRed)
    end
    -- 道具图标
    local itemSp1 = G_addSp(lotteryTenItem, ccp(centerX1, costY), drawPropCfg.pic, {anchorCcp=ccp(1, 0.5), scale = 0.4})

    -- 选择框
    local function selectFun()
        self.checked = not(self.checked)
        acJscsVoApi:setCheckTb(self.checked)
        self:updateUI()
    end
    local checkY = btnPosY2 - G_getH(lotteryOneItem)/2 - 20
    local checkBg = G_addSp(cell, ccp(G_SW/2 - 40, checkY), "ac_jscs_selectBg.png", {anchorCcp=ccp(0, 0.5)})
    local touchSp = G_addScale9Sp(checkBg, getCenterPoint(checkBg), "BlackAlphaBg.png", CCRect(10, 10, 1, 1), CCSizeMake(40, 40), {anchorCcp=ccp(0.5, 0.5), opacity=0, callFun=selectFun, layerNum=self.layerNum, touchNum=5} )
    local checkSp = G_addSp(checkBg, getCenterPoint(checkBg), "ac_jscs_selected.png", {anchorCcp=ccp(0.5, 0.5)})
    checkSp:setVisible(self.checked)
    local beginX = checkBg:getPositionX() + G_getW(checkBg) + 5
    G_addWrapLb(cell, ccp(beginX, checkY), getlocal("ac_jscs_lb5"), fontSize, self.tvW/2 - 10, {anchorCcp=ccp(0,0.5), lbType="left"})

    -- 金丝图标、数量以
    local critPropIcon = G_addSp(cell, ccp(self.tvW/2 - 100, checkY), critPropCfg.pic, {anchorCcp = ccp(1, 0.5), scale=0.5})
    local numLb = G_addLb(cell, ccp(critPropIcon:getPositionX(), critPropIcon:getPositionY()), "x"..critPropNum, G_getLS(20, 16), {anchorCcp=ccp(0, 0.5)})

    -- 有免费次数
    if hasFree then
        oneBtnStr:setString(getlocal("daily_lotto_tip_2"))     
        
        goldSp:setVisible(false)
        gemCostLb:setVisible(false)
        itemSp:setVisible(false)
        itemCostLb:setVisible(false)
    else
        local oneStr = getlocal("superEquip_getBtnLb", {1})
        if base.harmonyversion == 1 then
            oneStr = getlocal("sh_planeSkill__getBtn", {1})
        end
        oneBtnStr:setString(oneStr)
    end

    -- 军装没开
    if base.armyUniformSwitch~=1 then
        itemCostLb:setVisible(false)
        itemSp:setVisible(false)

        itemCostLb1:setVisible(false)
        itemSp1:setVisible(false)
    else
        -- 单抽
        if hasFree then -- 有免费次数
            goldSp:setVisible(false)
            gemCostLb:setVisible(false)
            itemSp:setVisible(false)
            itemCostLb:setVisible(false)
        elseif drawPropNum > 0 then -- 有抽奖券
            goldSp:setVisible(false)
            gemCostLb:setVisible(false)
            itemSp:setVisible(true)
            itemCostLb:setVisible(true)
        else -- 钻石数量
            goldSp:setVisible(true)
            gemCostLb:setVisible(true)
            itemSp:setVisible(false)
            itemCostLb:setVisible(false)
        end

        -- 十连
        if drawPropNum >= itemCostNum then -- 抽奖券够
            goldSp1:setVisible(false)
            gemCostLb1:setVisible(false)
            itemSp1:setVisible(true)
            itemCostLb1:setVisible(true)
        else -- 钻石数量
            goldSp1:setVisible(true)
            gemCostLb1:setVisible(true)
            itemSp1:setVisible(false)
            itemCostLb1:setVisible(false)
        end
    end

    -- 审核文字提示
    if base.harmonyversion == 1 then
        local showRate = vo.acCfg.showRate
        local rewardData = G_getShenHeAward("default")
        local rewardName = FormatItem(rewardData)[1].name
        local lbPosY2 = btnPosY2 + 60
        G_addWrapLb(cell, ccp(self.tvW/2, lbPosY2), getlocal("sh_ac_jscs_prompt1", {rewardName, showRate}), G_getLS(20, 16), self.tvW - 10, {anchorCcp=ccp(0.5, 0), lbType="center", childNum = 7})    
    end
end

-- 抽奖结果展示
function acJscsTab1:displayReward(reward, oldPoint, newPoint, useCritProp)
    if self.parent and self.parent:checkCanRefresh() == true and self.parent.displayReward then
        self.parent:displayReward(reward, oldPoint, newPoint, useCritProp)
    end
end

-- 选择奖励的弹板
function acJscsTab1:showRewardSelectDialog()
    local state = acJscsVoApi:checkCanChooseAndGetReward() -- 奖励领取状态
    local function sureFun(tag)        
        local function callBack(sData)
            if self:checkCanRefresh() == true then
                self:displayReward(sData.data.jscs.reward.aum)
                self:updateUI()
            end
        end
        if state == 1 then -- 领取选择奖励
            acJscsVoApi:select(tag, callBack)
        end
    end
    acJscsVoApi:showSelectSD(self.layerNum + 1, self, sureFun)
end

function acJscsTab1:updateUI()
    local acVo = acJscsVoApi:getAcVo()
    if acVo ~= nil then
        if activityVoApi:isStart(acVo) == false then
          
        elseif self ~= nil and self.tv ~= nil then
            local recordPoint=self.tv:getRecordPoint()
            self.tv:reloadData()
            self.tv:recoverToRecordPoint(recordPoint)
        end
    end
end

function acJscsTab1:dispose()
    spriteController:removePlist("public/armyUniform/armyUniformImage3.plist")
    spriteController:removeTexture("public/armyUniform/armyUniformImage3.pvr.ccz")
    self.tvW = nil
    self.tvH = nil
    self.tv = nil
    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer=nil
    end
end
