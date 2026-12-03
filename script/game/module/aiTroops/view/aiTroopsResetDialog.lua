aiTroopsResetDialog = smallDialog:new()
function aiTroopsResetDialog:new()

    local nc = {}
    setmetatable(nc, self)
    self.__index = self
    
    nc.thisW = 600
    nc.thisH = 730
    nc.checked = false -- 复选框的选中状态

    spriteController:addPlist("public/alienStone/alienStoneImage.plist")
    spriteController:addTexture("public/alienStone/alienStoneImage.pvr.ccz")

    return nc
end

function aiTroopsResetDialog:init(layerNum, callBack, aiVo)
    
    self.layerNum = layerNum+1
    self.callBack=callBack
    self.aiVo=aiVo

    self.dialogLayer = CCLayer:create()
    self.dialogLayer:setTouchPriority(-(self.layerNum - 1) * 20 - 1)
    self.dialogLayer:setBSwallowsTouches(true)
    
    self.bgLayer = LuaCCScale9Sprite:createWithSpriteFrameName("ac_common_smallBg.png", CCRect(134, 100, 2, 1), function()end)
    self.bgLayer:setContentSize(CCSizeMake(self.thisW, self.thisH))
    self.bgLayer:setTouchPriority((-(self.layerNum - 1) * 20 - 2))
    self.bgLayer:setPosition(getCenterPoint(self.dialogLayer))
    self.dialogLayer:addChild(self.bgLayer, 2)

    --遮罩层
    local touchDialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png", CCRect(10, 10, 1, 1), function()end)
    touchDialogBg:setTouchPriority(-(self.layerNum - 1) * 20 - 3)
    touchDialogBg:setContentSize(CCSizeMake(G_SW, G_SH))
    touchDialogBg:setOpacity(180)
    touchDialogBg:setPosition(getCenterPoint(self.dialogLayer))
    self.dialogLayer:addChild(touchDialogBg, 1)
    
    local titleStr=getlocal("aiTroops_lb103")
    local titleLb = GetTTFLabel(titleStr, 23)
    titleLb:setAnchorPoint(ccp(0.5, 0.5))
    titleLb:setPosition(self.thisW / 2, self.thisH - 25)
    titleLb:setColor(G_mainTitleColor)
    self.bgLayer:addChild(titleLb, 2)

    local function close()
        PlayEffect(audioCfg.mouseClick)
        if callBack then
            callBack(self.aiVo, true)
        end
        return self:close()
    end
    
    local closeBtnItem = GetButtonItem("ac_common_close.png", "ac_common_close_down.png", "ac_common_close_down.png", close)
    closeBtnItem:setAnchorPoint(ccp(1, 1))
    closeBtnItem:setPosition(self.thisW - 3, self.thisH+2)


    local closeBtn = CCMenu:createWithItem(closeBtnItem)
    -- closeBtn:addChild(closeBtnItem)
    closeBtn:setTouchPriority(-(self.layerNum - 1) * 20 - 9)
    closeBtn:setPosition(0, 0)
    self.bgLayer:addChild(closeBtn)
    
    self:initTableView()
    
    sceneGame:addChild(self.dialogLayer, self.layerNum)
    self.dialogLayer:setPosition(ccp(0, 0))
    
    self:show()
end

--设置对话框里的tableView
function aiTroopsResetDialog:initTableView()

    -- 黑色的背景
    local botHeight = 140
    local blackHeight = self.thisH - 60 - botHeight
    local blackBg = G_addScale9Sp(self.bgLayer, ccp(self.thisW/2, botHeight), "BlackAlphaBg.png", CCRect(10, 10, 1, 1), CCSizeMake(self.thisW - 6, blackHeight), {anchorCcp=ccp(0.5, 0), opacity=180})
    -- 一行描述
    local fontSize = G_getLS(20, 16)
    local descLb = G_addWrapLb(blackBg, ccp(G_getW(blackBg)/2, 5), getlocal("aiTroops_lb104"), fontSize, G_getW(blackBg) - 20, {anchorCcp=ccp(0.5, 0), lbType="center", fColor=G_ColorBlue})
    
    -- 道具背景
    local itemBg = G_addScale9Sp(blackBg, ccp(G_getW(blackBg)/2, descLb:getPositionY() + G_getH(descLb) + 10), "ai_itemContent_bg.png", CCRect(255, 50, 1, 1), CCSizeMake(G_getW(blackBg) - 20, blackHeight - G_getH(descLb) - 30), {anchorCcp=ccp(0.5, 0), childNum=1})
    self.descLb1 = G_addWrapLb(itemBg, ccp(G_getW(itemBg)/2, G_getH(itemBg) - 5), " ", fontSize, G_getW(itemBg) - 20, {anchorCcp=ccp(0.5, 1), lbType="center"})
    
    -- 高效还原花费的配置
    local costCfg
    for k,v in pairs(aiTroopsCfg.returnCost) do
        if self.aiVo.aiCfg.quality == v.quality and (self.aiVo.lv >= v.lv[1] and self.aiVo.lv <= v.lv[2]) and (self.aiVo.qhLv >= v.stren[1] and self.aiVo.qhLv <= v.stren[2]) then -- 等级范围、强度、品质
            costCfg = v
        end
    end
    local aid = self.aiVo.aid

    -- 花费价格
    self.gemCostNum = costCfg.cost -- 钻石数量
    self.costItem = FormatItem(costCfg.r)[1]
    self.itemCostNum = self.costItem.num -- 道具数量


    -- 按钮
    local btnStr = getlocal("aiTroops_lb106")
    if self.checked == true then
        btnStr = getlocal("aiTroops_lb107")
    end
    local function resetFun()
        if self.checked == true then -- 高效还原
            local itemNum = bagVoApi:getItemNumId(self.costItem.id) -- 拥有的道具数量

            local function realSwitchSubTab(fn,data)
                if itemNum >= self.itemCostNum then -- 道具够
                    -- bagVoApi:useItemNumId(self.costItem.id, self.itemCostNum)
                else -- 道具不够花钻石
                    local diffGems = playerVoApi:getGems()-self.gemCostNum 
                    playerVoApi:setValue("gems",diffGems)
                end

                self:updateData(data)
            end
            socketHelper:aitroop_re(2, aid, realSwitchSubTab) -- 道具数量没扣
        else -- 普通还原
            local function realSwitchSubTab(fn,data)
                self:updateData(data)
            end
            socketHelper:aitroop_re(1, aid, realSwitchSubTab)
        end

    end

    -- 确认弹板
    local function btnClick()
        PlayEffect(audioCfg.mouseClick)

        local isAtt=AITroopsFleetVoApi:isAtt(self.aiVo.aid)
        if isAtt==true then -- 已派出
            smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("aiTroops_lb110"),30)
            do return end
        end

        local function sure()
            smallDialog:showSureAndCancle("PanelHeaderPopup.png", CCSizeMake(500, 400), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), resetFun, getlocal("dialog_title_prompt"), getlocal("aiTroops_lb108"), nil, self.layerNum + 1, nil, nil, nil, getlocal("confirm"), getlocal("cancel"))
        end

        if self.checked == true then
            local itemNum = bagVoApi:getItemNumId(self.costItem.id) -- 拥有的道具数量
            if itemNum >= self.itemCostNum then -- 道具够
                sure()
            else -- 花钻石
                local function close()
                    self.callBack(self.aiVo)
                    self:close()
                end
                G_checkGem(self.gemCostNum,getlocal("aiTroops_lb109",{self.gemCostNum}),self.layerNum,sure,close)
            end
        else
            sure()
        end

    end

    local resetBtn, btnMenu=G_addBtn(self.bgLayer, self.layerNum, ccp(self.thisW/2, botHeight/2 - 15), btnStr, "ac_common_btn15.png", "ac_common_btn16.png", btnClick, {anchorCcp=ccp(0.5, 0.5), lbTag=1000, touchNum=4})
    self.btnLb = tolua.cast(resetBtn:getChildByTag(1000),"CCLabelTTF")

    -- 选择框
    local function selectFun()
        self.checked = not(self.checked)
        self:updateUI()
    end
    local checkY = btnMenu:getPositionY()
    local checkBg = G_addSp(self.bgLayer, ccp(btnMenu:getPositionX() + 80, checkY), "alien_stone_check_bg.png", {anchorCcp=ccp(0, 0.5)})
    local touchSp = G_addScale9Sp(checkBg, getCenterPoint(checkBg), "BlackAlphaBg.png", CCRect(10, 10, 1, 1), CCSizeMake(40, 40), {anchorCcp=ccp(0.5, 0.5), opacity=180, callFun=selectFun, layerNum=self.layerNum, touchNum=5} )
    self.checkSp = G_addSp(checkBg, getCenterPoint(checkBg), "alien_stone_check_flag.png", {anchorCcp=ccp(0.5, 0.5)})
    self.checkSp:setVisible(self.checked)
    local beginX = checkBg:getPositionX() + G_getW(checkBg) + 5
    G_addWrapLb(self.bgLayer, ccp(beginX, checkY), getlocal("aiTroops_lb107"), fontSize, G_getW(self.bgLayer) - beginX - 10, {anchorCcp=ccp(0,0.5), lbType="left"})

    -- 花费
    local costY = btnMenu:getPositionY() + 25 + 20
    self.goldSp = G_addSp(self.bgLayer, ccp(self.thisW/2, costY), "IconGold.png", {anchorCcp=ccp(1, 0.5)})
    self.goldSp:setVisible(false)
    -- 道具图标
    self.itemSp = G_addSp(self.bgLayer, ccp(self.thisW/2, costY), self.costItem.pic, {anchorCcp=ccp(1, 0.5), scale = 0.4})
    self.itemSp:setVisible(false)
    -- 道具数量lb
    local itemNum = bagVoApi:getItemNumId(self.costItem.id)
    self.itemCostLb = G_addLb(self.bgLayer, ccp(self.thisW/2 + 5, costY), itemNum.."/"..self.itemCostNum, fontSize, {anchorCcp=ccp(0,0.5)})

    -- 或
    self.lbOr = G_addLb(self.bgLayer, ccp(self.thisW/2, costY), getlocal("alienArms_or"), fontSize, {anchorCcp=ccp(0.5, 0.5)})

    -- 钻石数量lb
    self.gemCostLb = G_addLb(self.bgLayer, ccp(self.thisW/2 + 5, costY), self.gemCostNum, fontSize, {anchorCcp=ccp(0,0.5)})

    -- tv
    local tvPosY = 5
    self.tvH = self.descLb1:getPositionY() - G_getH(self.descLb1) - tvPosY - 5
    local tvLen = 1
    local function callFun(cell,idx,cellH)
        self:tvHandler(cell,idx,cellH)
    end
    local function callFun2(isMoved)
        self.isMoved = isMoved
    end
    self.tvW = G_getW(itemBg)
    self.tv = G_addTv(itemBg, ccp(0, 5), self.layerNum, CCSizeMake(self.tvW, self.tvH), callFun, callFun2, self.tvH, tvLen)

end

function aiTroopsResetDialog:tvHandler(cell,idx,cellH)
    local rate = 1 -- 返还比例
    if self.checked == true then
        self.itemCostLb:setVisible(true)
        self.btnLb:setString(getlocal("aiTroops_lb107")) -- 按钮文字
        local itemNum = bagVoApi:getItemNumId(self.costItem.id) -- 拥有的道具数量
        if itemNum >= self.itemCostNum then
            self.itemSp:setVisible(true)
            self.goldSp:setVisible(false)
            
            self.itemCostLb:setString(itemNum.."/"..self.itemCostNum)
            self.gemCostLb:setVisible(false)
            self.lbOr:setVisible(false)

            -- 位置调整
            self.itemSp:setPositionX(self.thisW/2)
            self.itemCostLb:setPositionX(self.thisW/2 + 5)
        else
            self.itemCostLb:setColor(G_ColorRed)
            self.goldSp:setVisible(true)
            self.itemSp:setVisible(true)
            self.gemCostLb:setVisible(true)
            self.gemCostLb:setString("x"..self.gemCostNum)
            self.lbOr:setVisible(true)
            if playerVoApi:getGems() < self.gemCostNum then -- 不够
                self.gemCostLb:setColor(G_ColorRed)
            end

            -- 位置调整
            self.itemCostLb:setPositionX(self.lbOr:getPositionX() - G_getW(self.lbOr)/2 - 5 - G_getW(self.itemCostLb))
            self.itemSp:setPositionX(self.itemCostLb:getPositionX() - 5)
            self.goldSp:setPositionX(self.lbOr:getPositionX() + G_getW(self.lbOr)/2 + G_getW(self.goldSp))
            self.gemCostLb:setPositionX(self.goldSp:getPositionX() + 5)
        end
        rate = aiTroopsCfg.returnAllRate
    else
        self.btnLb:setString(getlocal("aiTroops_lb106"))
        self.itemSp:setVisible(false)
        self.goldSp:setVisible(false)
        self.itemCostLb:setVisible(false)
        self.gemCostLb:setVisible(false)
        self.lbOr:setVisible(false)
        rate = aiTroopsCfg.returnRate
    end
    self.descLb1:setString(getlocal("aiTroops_lb105", {rate * 100}))
    self.checkSp:setVisible(self.checked)

    -- 奖励道具
    local rewardData = self:getShowReward()
    local itemBeginY = cellH - 10
    local itemWidth = self.tvW/4
    local itembeginX = itemWidth/2
    for k, v in pairs(rewardData) do
        local posX = itembeginX + (k%4 - 1) * itemWidth
        if k%4 == 0 then
            posX = itembeginX + (4 - 1) * itemWidth
        end
        v.num = v.num * rate
        local posY = itemBeginY - (math.ceil(k/4) - 1) * (itemWidth + 10)
        local icon,iconScale = G_getItemIcon(v,100,true,self.layerNum)
        icon:setTouchPriority(-(self.layerNum-1)*20-6)
        icon:setAnchorPoint(ccp(0.5, 1))
        icon:setPosition(posX, posY)
        cell:addChild(icon, 1)

        local numLabel = GetTTFLabel("x"..FormatNumber(math.ceil(v.num)), 20 / iconScale)
        numLabel:setAnchorPoint(ccp(0, 0))
        numLabel:setPosition(10, 5)
        icon:addChild(numLabel, 1)
    end
end

function aiTroopsResetDialog:updateUI()
    if self ~= nil and self.tv ~= nil then
        local recordPoint = self.tv:getRecordPoint()
        self.tv:reloadData()
        self.tv:recoverToRecordPoint(recordPoint)
    end
end

-- 还原奖励统计
function aiTroopsResetDialog:getShowReward()
    local reward={} -- 最终返还的总的奖励
    if self.aiVo.lv > 1 then -- 升级经验
        local expItem = FormatItem(aiTroopsCfg.lvUpProp[1].r)[1]
        local totalExpCount = 0
        -- 升级消耗的总经验值
        local levelCostCfg=aiTroopsCfg.lelvelExp[1]
        for i = 1, (self.aiVo.lv-1) do
            if levelCostCfg[i] then
                totalExpCount = totalExpCount + levelCostCfg[i]
            end
        end
        expItem.num = totalExpCount
        table.insert(reward,expItem)
    end

    if self.aiVo.qhLv > 0 then -- 强化
        local strenNeedCfg = self.aiVo.strenList.strenNeed
        for i1 = 1, self.aiVo.qhLv do
            local singleNeed = FormatItem(strenNeedCfg[i1]) -- 某一等级强化需要的道具
            for k,v in pairs(singleNeed) do
                local had = false
                for k1,v1 in pairs(reward) do
                    if v1 and v1.type == v.type and v1.key == v.key then
                        reward[k1].num = reward[k1].num + v.num
                        had = true
                        break
                    end
                end
                if had == false then
                    table.insert(reward,v)
                end
            end
        end
    end

    local curAiCfg = self.aiVo.aiCfg
    local function getItem()
        if curAiCfg.preId ~= nil then -- 由哪个AI突破得到的
            local tupoNeed = FormatItem(aiTroopsCfg.aiList[curAiCfg.preId].tupoNeed)
            for k,v in pairs(tupoNeed) do
                local had = false
                for k1,v1 in pairs(reward) do
                    if v1 and v1.type == v.type and v1.key == v.key then
                        reward[k1].num = reward[k1].num + v.num
                        had = true
                        break
                    end
                end
                if had == false then
                    table.insert(reward,v)
                end
            end
            curAiCfg = aiTroopsCfg.aiList[curAiCfg.preId]
            getItem()
        end
    end
    if self.aiVo.aiCfg.quality > 1 then  -- 突破
        getItem()
    end


    return reward
end

function aiTroopsResetDialog:updateData(data)
    local ret,sData=base:checkServerData(data)
    if ret==true and sData.data then
        AITroopsFleetVoApi:updateVo(sData.data)

        if sData.data.reward then
            FormatItem2(sData.data.reward, false, true)
        end

        -- 刷新AI部队数据
        local vo=AITroopsFleetVoApi:getAiTroopsVo()
        if self.aiVo.aiCfg.quality > 1 and sData.data.aitroop.troops then
            for k,v in pairs(sData.data.aitroop.troops) do
                local id = tonumber(RemoveFirstChar(k))
                if math.floor(id/100) == math.floor(self.aiVo.id/100) then
                    self.aiVo=aiVo:new(k, v)
                end
            end
        else
            for k,v in pairs(vo.troops) do
                if v.aid==self.aiVo.aid then
                    self.aiVo=v
                end
            end
        end

        if self.callBack then
            self.callBack(self.aiVo, true)
        end
        self:close()
    end
end

function aiTroopsResetDialog:dispose()
    spriteController:removePlist("public/alienStone/alienStoneImage.plist")
    spriteController:removeTexture("public/alienStone/alienStoneImage.pvr.ccz")
    self.thisW = nil
    self.thisH = nil
    self.aiVo = nil
    self.tvW = nil
    self.tvH = nil
    self.tv = nil
    self.checked = nil
    self.layerNum = nil
    self.callBack = nil
    self.gemCostNum = nil
    self.costItem = nil
    self.itemCostNum = nil
    self.goldSp = nil
    self.itemSp = nil
    self.itemCostLb = nil
    self.gemCostLb = nil
    self.lbOr = nil
    self.descLb1 = nil
    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer = nil
	end
	if self.dialogLayer~=nil then
        self.dialogLayer:removeFromParentAndCleanup(true)
        self.dialogLayer = nil
    end
    self = nil
end
