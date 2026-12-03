acSlhtTab1=commonDialog:new()

function acSlhtTab1:new()
    local nc={}
    setmetatable(nc, self)
    self.__index=self

    G_ap("public/acXzzz/acXzzzEff") -- 珍宝箱

    return nc
end


function acSlhtTab1:dispose()
    G_rp("public/acXzzz/acXzzzEff") -- 珍宝箱
    G_rj("public/acSlht/ac_slht_bkg.jpg")

    self.layerNum = nil
    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer=nil
    end
    self = nil
end

function acSlhtTab1:init(layerNum,parent)
    self.doTick = false
    self.bgLayer=CCLayer:create()
    self.layerNum=layerNum
    self.parent=parent
    self.boxW, self.boxH = 47, 47
    self.propSetInfo = {}
    self.itemGrid = {}
    self.shapeSpTb = {}
    self.mapData = {}
    self.doubleId = nil -- 双倍奖励的下标
    self.vo = acSlhtVoApi:getAcVo()
    self.finishFlag = nil

    self.itemCfg = acSlhtVoApi:getAcCfg("p1")
    self.allItemInfo = FormatItem(self.itemCfg, nil, true)
    self.topCfg = acSlhtVoApi:getAcCfg("initBox")

    -- 形状配置
    self.shapeShowCfg_spReward={
        {0, 1, 1, 1, 0},
        {1, 1, 1, 1, 1},
        {1, 1, 1, 1, 1},
        {1, 1, 1, 1, 1},
        {0, 1, 1, 1, 0},
    }
    self.shapeShowCfg = {
        {{1, 1, 1, 1}, {1, 1, 1, 1}},
        {{1, 1}, {1, 1}},
        {{0, 1, 0}, {1, 1, 1}},
        {{1, 1}},
        {{1, 1, 1, 1}},
        {{1, 1, 1}, {1, 0, 0}},
        {{0, 1, 1}, {1, 1, 0}},
        {{1}},
        {{1, 1}},
    }

    -- 奖励区域每个格子对应的物品id
    self.itemPosInfo = {}

    -- 格子形状配置 pos 左上角位置
    self.itemPosCfg = {
        {1, 1}, -- 大奖
        {3, 6},
        {5, 5},
        {1, 7},
        {6, 1},
        {4, 7},
        {9, 5},
        {7, 5},
        {8, 1},
        {10, 4},
        {10, 6},
        {10, 8},
    }

    local flag, cur = acSlhtVoApi:getChooseIdx()
    self.selectRIdx = cur

    self:initTableView()

    return self.bgLayer
end

function acSlhtTab1:initTableView()
    -- 背景
    self.bkg = G_addSp_noPlist(self.bgLayer,"public/acSlht/ac_slht_bkg.jpg",ccp(G_SW/2,G_SH-80),{anchorCcp=ccp(0.5,1), childNum=0})

    local sy=G_SH-180
    local fontSize = G_getLS(20, 18)

    -- 活动时间
    local timeStr1,timeStr2 = acSlhtVoApi:getTimeStr()
    local timeLabel1 = G_addLb(self.bgLayer, ccp(G_SW/2, sy), getlocal("activity_timeLabel")..":", fontSize, {anchorCcp=ccp(0.5, 0),childNum=12,fColor=G_subTitleColor})
    local timeLabel11 = G_addLb(self.bgLayer, ccp(G_SW/2, sy-2), timeStr1, fontSize, {anchorCcp=ccp(0.5, 1),childNum=12})
    -- i
    G_addInfoBtn(self.bgLayer, self.layerNum, ccp(G_SW-20, sy), 7, "ac_slht_info", {touchNum=6,anchorCcp=ccp(1, 0.5), paramTb={}, childNum=12, labelCanScroll=true})

    -- 暂存区
    self:refreshTopContent()

    -- 大奖剩余带走次数
    local txtBg = G_addSp(self.bkg, ccp(G_getW(self.bkg)/2, G_getH(self.bkg)-500), "ac_slht_txtBg1.png", {anchorCcp=ccp(0.5, 0.5),childNum=1})
    local ln = acSlhtVoApi:getRewardGetNum(1)
    local lb = G_addWrapLb(txtBg, getCenterPoint(txtBg), getlocal("ac_slht_ln"), G_getLS(20,16), G_getW(txtBg) - 20, {anchorCcp=ccp(0.5,0.5), childNum=2, lbType="center", lbTypeV="center"})

    -- 奖励打包部分
    self.itemLayerX, self.itemLayerY = 135, 145 + (G_SH-1136)
    local botCfg = acSlhtVoApi:getAcCfg("getBox")
    local rn, cn = botCfg[1], botCfg[2]

    self:refreshRewardContent()
    self.touchRect = CCRect(0, G_SH-1136, G_SW, self.itemLayerY + rn*self.boxH)
    
    self.touchLayer = CCLayer:create()
    self.touchLayer:setPosition(ccp(0, 0))
    self.bgLayer:addChild(self.touchLayer, 5)

    local function tmpHandler(...)
        return self:touchEvent(...)
    end
    self.touchLayer:registerScriptTouchHandler(tmpHandler, false, -(self.layerNum - 1) * 20 - 10, true)
    self.touchLayer:setTouchPriority(-(self.layerNum - 1) * 20 - 10)
    self.touchLayer:setTouchEnabled(true)

    -- 奖励预览、概率公示
    local btnY = G_SH-270
    local function btnTouch(tag, obj)
        if G_checkClickEnable() == false then
            do
                return
            end
        else
            base.setWaitTime = G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)

        if tag == 1 then -- 预览
            local rwdTb = FormatItem(acSlhtVoApi:getAcCfg("sp"), nil, true)
            acSlhtVoApi:showRewardSD(self.layerNum+1, rwdTb, getlocal("ac_zbjlds_rewardDisplay"), {noFormat=true, showProNum=true})
        elseif tag == 2 then -- 记录
            local function callback(log)
                acSlhtVoApi:showLogSD(log, self.layerNum+1)
            end
            acSlhtVoApi:requestLog(callback)
        elseif tag == 3 then -- 概率公示
            G_showLotteryPercentSD({layerNum=self.layerNum+1, parent=self.parent, propList=acSlhtVoApi:getLotteryPercentList()})
        elseif tag == 4 then
            self.propSetInfo = {}
            G_setCache("slht_propSet_data"..self.vo.st,"")
            self:updateUI()
        end
    end
    G_addBtn(self.bgLayer,self.layerNum,ccp(G_SW-42, 105),nil,"adj_icon_rewardPreview.png","adj_icon_rewardPreview.png",btnTouch,{anchorCcp=ccp(0.5,0.5),touchNum=12,tag=1})
    G_addBtn(self.bgLayer,self.layerNum,ccp(43, 105),nil,"adj_icon_record.png","adj_icon_record.png",btnTouch,{anchorCcp=ccp(0.5,0.5),touchNum=12,tag=2})
    G_addBtn(self.bgLayer, self.layerNum, ccp(43, G_SH-300), "", "newUI_btn24.png", "newUI_btn24.png", btnTouch, {tag=3, anchorCcp=ccp(0.5, 0.5), touchNum=12, childNum=2})
    G_addBtn(self.bgLayer, self.layerNum, ccp(G_SW-42, 185), "", "ac_slht_clear.png", "ac_slht_clear.png", btnTouch, {tag=4, anchorCcp=ccp(0.5, 0.5), touchNum=12, childNum=2})
    -- 团结礼包
    if base.tjlb ~= 0 then
        local function jumpFunc()
            if G_checkClickEnable() == false then
                do
                    return
                end
            else
                base.setWaitTime = G_getCurDeviceMillTime()
            end
            PlayEffect(audioCfg.mouseClick)

            G_closeAllCommonDialog()
            mainUiQuickBtn:showDailyHappy("tjlb")
        end
        local btn_tjlb, btn_tjlbMenu = G_addBtn(self.bgLayer, self.layerNum, ccp(43, G_SH - 210), "",
            "tjlb_enterIcon.png", "tjlb_enterIcon.png", jumpFunc, {
                anchorCcp = ccp(0.5, 0.5),
                childNum = 1
            })
        local enterSp = G_addOneEff(btn_tjlb, ccp(G_getW(btn_tjlb) / 2, G_getH(btn_tjlb) / 2 + 15), 9,
            "ac_xzzz_tjlbEff", {
                anchorCcp = ccp(0.5, 0.5),
                delay = 0.1,
                startIdx = 0,
                blendInfo = {GL_SRC_ALPHA, GL_ONE},
                scale = 1
            })
        local lbBg = G_addSp(btn_tjlb, ccp(G_getW(btn_tjlb) / 2, 27), "common_tjlb_lbBg.png", {
            anchorCcp = ccp(0.5, 1),
            childNum = 2,
            noTouch = true
        })
        G_addLb(lbBg, getCenterPoint(lbBg), getlocal("activity_tjlb_title"), G_getLS(18, 16), {
            anchorCcp = ccp(0.5, 0.5),
            childNum = 3,
            fColor11 = ccc3(255, 227, 122)
        })
    end

    -- 相关道具
    self:refreshItemNode()

    -- 按钮
    self:refreshBtn()
end

function acSlhtTab1:refreshItemNode()
    if self.itemNode and tolua.cast(self.itemNode, "CCNode") then
        self.itemNode:removeFromParentAndCleanup(true)
        self.itemNode = nil
    end

    -- 相关道具
    local itemNode=CCNode:create()
    itemNode:setAnchorPoint(ccp(0, 0.5))
    itemNode:setPosition(ccp(340, G_SH - 235))
    self.bgLayer:addChild(itemNode, 4)
    self.itemNode = itemNode

    local nodeW = 0

    local function getHandler(a, b, tag)
        if G_checkClickEnable() == false then
            do
                return
            end
        else
            base.setWaitTime = G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)

        if tag == 1 then -- 线索道具
            local wayTb = {"slhtGift", "tjlb", "slht"}
            local function closeCF()
                if self.parent and self.parent.update then
                    self.parent:update()
                end
            end
            local params = {closeCallBack = closeCF,layerNum = self.layerNum+1, titleStr = getlocal("tactical_getWay"), width = 570, height = 730, dataTb={acType="slht", wayTb=wayTb, noTouch=true}}
            G_acPropGetWaySD(params)
        elseif tag == 2 then -- 解锁道具
            G_closeAllCommonDialog()
            mainUiQuickBtn:showDailyHappy("tjlb")
        end
    end
    
    -- 线索
    local iconSize = 40
    local rewardPropInfo = acSlhtVoApi:getRewardPropInfo()
    local shopIcon=G_getItemIcon(rewardPropInfo, iconSize, true, self.layerNum, nil, nil, nil, nil, nil, nil, nil, nil, nil, nil, 1)
    if shopIcon then
        local nBg1 = G_addScale9Sp(itemNode, ccp(nodeW, 0), "newUI_numBkg.png", CCRect(15, 15, 1, 1), CCSizeMake(100, 34), {anchorCcp=ccp(0, 0.5), childNum=1})

        -- 图标
        shopIcon:setAnchorPoint(ccp(0.5, 0.5))
        shopIcon:setPosition(ccp(0, G_getH(nBg1)/2))
        shopIcon:setTouchPriority(-(self.layerNum-1)*20-3)
        nBg1:addChild(shopIcon,2)
        
        -- 数量
        local ownNum = acSlhtVoApi:getAcItemNum(rewardPropInfo.key)
        local numLb1 = G_addLb(nBg1, getCenterPoint(nBg1), FormatNumber(ownNum), 20, {anchorCcp=ccp(0.5, 0.5), childNum=2})

        nodeW = nodeW + G_getW(nBg1)
        -- 获取途径
        local getSp = G_addSp(nBg1, ccp(G_getW(nBg1), shopIcon:getPositionY()), "newUI_plusBtn.png", {anchorCcp=ccp(0, 0.5), childNum=2, tag = 1, layerNum=self.layerNum, callFun=getHandler, touchNum=8})

        nodeW = nodeW + G_getW(getSp) + 30
    end

    -- 解锁格子道具
    local unlockPropInfo = acSlhtVoApi:getUnlockPropInfo()
    local unlockIcon=G_getItemIcon(unlockPropInfo, iconSize, true, self.layerNum, nil, nil, nil, nil, nil, nil, nil, nil, nil, nil, 1)
    if unlockIcon then
        local nBg2 = G_addScale9Sp(itemNode, ccp(nodeW, 0), "newUI_numBkg.png", CCRect(15, 15, 1, 1), CCSizeMake(100, 34), {anchorCcp=ccp(0, 0.5), childNum=1})

        -- 图标
        unlockIcon:setAnchorPoint(ccp(0.5, 0.5))
        unlockIcon:setPosition(ccp(0, G_getH(nBg2)/2))
        unlockIcon:setTouchPriority(-(self.layerNum-1)*20-3)
        nBg2:addChild(unlockIcon,2)
        
        -- 数量
        local ownNum = acSlhtVoApi:getAcItemNum(unlockPropInfo.key)
        local numLb2 = G_addLb(nBg2, getCenterPoint(nBg2), FormatNumber(ownNum), 20, {anchorCcp=ccp(0.5, 0.5), childNum=2})

        nodeW = nodeW + G_getW(nBg2)
        -- 获取途径
        local getSp = G_addSp(nBg2, ccp(G_getW(nBg2), unlockIcon:getPositionY()), "newUI_plusBtn.png", {anchorCcp=ccp(0, 0.5),childNum=2, tag=2, layerNum=self.layerNum, callFun=getHandler, touchNum=8})
    end

    itemNode:setContentSize(CCSizeMake(nodeW,1))
end

function acSlhtTab1:refreshBtn()
    -- 剩余免费次数
    local freeNum = acSlhtVoApi:getFreeNum()
    local btnY = 105
    local costNum = acSlhtVoApi:getAcCfg("cGet")

    if self.btnNode and G_isNull(self.btnNode) == false then
		self.btnNode:removeFromParentAndCleanup(true)
		self.btnNode = nil
	end
	self.btnNode = CCNode:create()
	self.btnNode:setAnchorPoint(ccp(0.5,0.5))
    self.btnNode:setPosition(ccp(G_SW/2, G_SH/2))
    self.btnNode:setContentSize(CCSizeMake(G_SW, G_SH))
	self.bgLayer:addChild(self.btnNode, 4)

    local botCfg = acSlhtVoApi:getAcCfg("getBox")
    local rn, cn = botCfg[1], botCfg[2]


    -- 需要打包的奖励
    local idTb = {}
    local tempNumTb = {}
    for k, v in pairs(self.propSetInfo) do
        if type(v) == "table" and v[3] then
            table.insert(idTb, v[3])

            if tempNumTb["i"..v[3]] then
                tempNumTb["i"..v[3]] = tempNumTb["i"..v[3]] + 1
            else
                tempNumTb["i"..v[3]] = 1
            end
        end
    end

    local function getFunc()
        if G_checkClickEnable()==false then
            do return end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end 
        PlayEffect(audioCfg.mouseClick)

        -- 是不是占着没解锁的格子
        local needUnlock = false
        for k, v in pairs(self.itemGrid) do
            local bx, by = math.ceil(k/cn), k%cn == 0 and cn or k%cn
            if self:checkHasItem(bx, by) and acSlhtVoApi:getBoxStatue(bx, by) == -2 then
                needUnlock = true
                do break end
            end
        end

        -- 只放了一个双倍奖励
        local setNum_double = 0
        local totalSetNum = 0
        for idx, value in pairs(self.propSetInfo) do
            if type(value) == "table" and value[3] then
                if self.allItemInfo[value[3]] and self.allItemInfo[value[3]].type == "slht" and self.allItemInfo[value[3]].key == "p4" then
                    setNum_double = setNum_double + 1
                end
                totalSetNum = totalSetNum + 1
            end
        end

        if needUnlock == true then
            G_showTipsDialog(getlocal("ac_slht_unlockTip"))
        elseif totalSetNum == 1 and setNum_double > 0 then
            G_showTipsDialog(getlocal("ac_slht_oneTip1"))
        else
            local function getCallBack(rewardData)
                local rTb = FormatItem(rewardData)
                local params = {layerNum=self.layerNum+2, parent=self, rewardTb=rTb, noFormat=true, skipFlag=true}
                G_showRewardGetActionSD(params)

                for k, v in pairs(rTb) do
                    G_addPlayerAward(v.type,v.key,v.id,v.num)
                end

                G_setCache("slht_propSet_data"..self.vo.st, "")
                self.propSetInfo = {}
                self.doubleId = nil
                self:updateUI()
            end
            -- 是不是有免费次数
            local free 
            if acSlhtVoApi:getFreeNum() > 0 then
                free = 1
            end

            -- 提示
            local function sureFunc()
                acSlhtVoApi:takeReward(idTb, self.doubleId, free, getCallBack)
            end
            smallDialog:showSureAndCancle("PanelHeaderPopup.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),sureFunc,getlocal("dialog_title_prompt"),getlocal("ac_slht_getTip"),nil,self.layerNum+1) 
        end
    end

    local btnGet = G_addBtn(self.btnNode, self.layerNum, ccp(G_SW/2, btnY), getlocal("ac_slht_btn"), "newUI_btn4.png", "newUI_btn4.png", getFunc, {anchorCcp=ccp(0.5, 0.5), touchNum=12, tag=i, lbTag=111})
    if #idTb <= 0 then -- 奖励区没放奖励
        btnGet:setEnabled(false)
    end

    local costY = -20

    if freeNum > 0 then
        G_addLb(btnGet, ccp(G_getW(btnGet)/2, costY), getlocal("activity_equipSearch_free_btn"), G_getLS(20, 18), {anchorCcp=ccp(0.5, 0.5), childNum=1, fColor=ccc3(227, 139, 105)})
    else
        -- 消耗
        local iconSize = 50
        local nodeW = 0
        local costNode = CCNode:create()
        costNode:setAnchorPoint(ccp(0.5,0.5))
        btnGet:addChild(costNode, 3)

        local goldIcon = G_addSp(costNode, ccp(nodeW, 0), "IconGold.png", {anchorCcp=ccp(0, 0.5), scale = 0.8,childNum=1}) 
        nodeW = nodeW + G_getW(goldIcon)*0.8 + 10
        -- 代币拥有数量
        local numLb = G_addLb(costNode, ccp(nodeW, 0), costNum, G_getLS(20, 18), {anchorCcp=ccp(0, 0.5), childNum=1})
        nodeW = nodeW + G_getW(numLb)
        if playerVoApi:getGems() < costNum then
            numLb:setColor(G_ColorRed)
            btnGet:setEnabled(false)
        end
        costNode:setContentSize(CCSizeMake(nodeW,1))
        costNode:setPosition(ccp(G_getW(btnGet)/2, costY))
    end
end

-- 某个位置是不是可以放道具
function acSlhtTab1:checkCanSet(itemIdx, gx, gy, isTouch)
    local shapeType = acSlhtVoApi:getItemShapeType(itemIdx)
    local shapeCfg = shapeType == 0 and self.shapeShowCfg_spReward or self.shapeShowCfg[shapeType]

    local flag = true
    if shapeCfg then
        -- 某个格子上是不是有道具
        local rNum, cNum = #shapeCfg, #shapeCfg[1] -- 几行几列
        for bx = 1, rNum, 1 do
            for by = 1, cNum, 1 do
                if shapeCfg[bx][by] == 1 and self:checkHasItem(bx + gx - 1, by + gy - 1, nil, isTouch) then
                    flag = false
                    do break end
                end
            end
        end
    end
    return flag
end

function acSlhtTab1:checkHasItemNew(bx, by, gridId, isTouch)
    local getBox = acSlhtVoApi:getAcCfg("getBox")
    if gridId then
        bx, by = math.ceil(gridId/getBox[2]), gridId%getBox[2]
    end
    if bx > getBox[1] or by > getBox[2] then
        do return true end
    end

    if self.mapData and next(self.mapData) then
        local idx = self.mapData[bx.."_"..by]
        print("走这了吗、、、bx, by、、、", bx, by, idx)
        if idx == -1 then
            return true
        elseif isTouch == true and self.moveItemIdx == idx then
            return false
        elseif idx ~= nil then
            return true
        end
    end
    return false
end

function acSlhtTab1:checkHasItem(bx, by, gridId, isTouch)
    local getBox = acSlhtVoApi:getAcCfg("getBox")
    if gridId then
        bx, by = math.ceil(gridId/getBox[2]), gridId%getBox[2] == 0 and getBox[2] or gridId%getBox[2]
    end
    if bx > getBox[1] or by > getBox[2] then
        do return true end
    end

    local idx
    local flag = false
    if next(self.propSetInfo) then
        for k, v in pairs(self.propSetInfo) do
            if type(v) == "table" then
                local x, y, itemIdx = v[1], v[2], v[3]
            
                local shapeType = acSlhtVoApi:getItemShapeType(itemIdx)
                local shapeCfg = shapeType == 0 and self.shapeShowCfg_spReward or self.shapeShowCfg[shapeType]
                local rNum, cNum = #shapeCfg, #shapeCfg[1] -- 几行几列
                
                for i1 = 1, rNum, 1 do
                    for i2 = 1, cNum, 1 do
                        if shapeCfg[i1][i2] == 1 and ((x + i1 - 1 == bx and y + i2 - 1 == by) or (acSlhtVoApi:getBoxStatue(bx, by) == -1)) then
                            flag = true
                            idx = k
                            do break end
                        end
                    end
                    if flag == true then
                        do break end
                    end
                end
                if flag == true then
                    do break end
                end
            end

        end
    else
        flag = acSlhtVoApi:getBoxStatue(bx, by) == -1
    end

    return flag, idx
end

--当前触摸点是否有物品
function acSlhtTab1:isHasItemGridTouched(x, y)
    local botCfg = acSlhtVoApi:getAcCfg("getBox")
    local rn, cn = botCfg[1], botCfg[2]

    for k, v in pairs(self.itemGrid) do
        local itemGridSp = tolua.cast(self.itemGrid[k], "CCSprite")
        local bx, by = math.ceil(k/cn), k%cn == 0 and cn or k%cn

        if itemGridSp then
            px, py = G_getPx(itemGridSp) + self.itemLayerX, self.itemLayerY + G_getPy(itemGridSp)
            pw, ph = G_getW(itemGridSp), G_getH(itemGridSp)
            rect = CCRect(px - pw * 0.5, py - ph * 0.5, pw, ph)
            -- 点到的是哪个格子
            if rect:containsPoint(ccp(x, y)) == true then
                return true, k
            end
        end
    end

    return false
end


function acSlhtTab1:touchEvent(fn, x, y, touch)
    if fn == "began" then
        if type(self.touchArr) ~= "table" then
            self.touchArr = {}
        end
        if self.touchEnable == false or SizeOfTable(self.touchArr) >= 1 or self.touchRect:containsPoint(ccp(x, y)) == false then
            return 0
        end

        local flag, gridId = self:isHasItemGridTouched(x, y)

        if not flag then
            return 0
        end

        if gridId > 0 and (not self:checkHasItem(nil, nil, gridId)) then
            return 0
        end

        self.touchedGridId = gridId -- 展现的位置

        if gridId > 0 then
            -- 奖励区的第几个物品
            local flag, idx = self:checkHasItem(nil, nil, gridId)
            self.moveItemIdx = idx
            self.touchedShapeview = tolua.cast(self.shapeSpTb[idx], "CCSprite")
            self.propSetInfo_clone = G_clone(self.propSetInfo)
            if idx then
                self.propSetInfo[self.moveItemIdx] = nil
            end
        end

        if (not self.touchedShapeview) and (not tolua.cast(self.touchedShapeview, "CCSprite")) then
            return 0
        end

        self.isMoved = false
        self.touchArr[touch] = touch
        local touchIndex = 0
        for k, v in pairs(self.touchArr) do
            local temTouch = tolua.cast(v, "CCTouch")
            if self and temTouch then
                if touchIndex == 0 then
                    self.firstOldPos = CCDirector:sharedDirector():convertToGL(temTouch:getLocationInView())
                else
                    self.secondOldPos = CCDirector:sharedDirector():convertToGL(temTouch:getLocationInView())
                end
            end
            touchIndex = touchIndex + 1
        end
        if touchIndex == 1 then
            self.secondOldPos = nil
            self.lastTouchDownPoint = self.firstOldPos
        end
        if SizeOfTable(self.touchArr) > 1 then
            self.multTouch = true
        else
            self.multTouch = false
        end
        return 1
    elseif fn == "moved" then
        if self.touchEnable == false then
            do
                return
            end
        end

        self.isMoved = true
        if self.multTouch == true then --双点触摸

        else --单点触摸
            local curPos = CCDirector:sharedDirector():convertToGL(touch:getLocationInView())
            local moveDisPos = ccpSub(curPos, self.firstOldPos)
            -- 部分安卓设备可能存在灵敏度问题
            local moveDisTmp = ccpSub(curPos, self.lastTouchDownPoint)
            if G_isIOS() == false then
                if (math.abs(moveDisTmp.y) + math.abs(moveDisTmp.x)) < 13 then
                    self.isMoved = false
                    do return end
                end
            else
                if (math.abs(moveDisTmp.y) + math.abs(moveDisTmp.x)) < 30 then
                    self.isMoved = false
                    do return end
                end
            end
            local tmpPos = ccpAdd(ccp(G_getPx(self.touchedShapeview), G_getPy(self.touchedShapeview)), ccp(moveDisPos.x, moveDisPos.y))

            -- -- 左上角坐标
            -- local flag, showSlotIdx = self:isHasItemGridTouched(tmpPos.x + self.itemLayerX + self.boxW/2, tmpPos.y + self.itemLayerY - self.boxH/2)

            -- local itemGridSp = self.itemGrid[showSlotIdx]
            -- if itemGridSp then
            --     local showPos = ccp(G_getPx(itemGridSp) - self.boxW/2, G_getPy(itemGridSp)+ self.boxH/2)
            --     self.touchedShapeview:setPosition(showPos)
            -- end

            self.touchedShapeview:setPosition(tmpPos)
        
            self.firstOldPos = curPos

            if self.isMoving == false then
                self.boxLayer:reorderChild(self.touchedShapeview, 3)
            end
            self.isMoving = true
        end
    elseif fn == "ended" then
        if self.touchEnable == false then
            do return end
        end
        if self.touchArr[touch] ~= nil then
            self.touchArr[touch] = nil
            local touchIndex = 0
            for k, v in pairs(self.touchArr) do
                if touchIndex == 0 then
                    self.firstOldPos = CCDirector:sharedDirector():convertToGL(v:getLocationInView())
                else
                    self.secondOldPos = CCDirector:sharedDirector():convertToGL(v:getLocationInView())
                end
                touchIndex = touchIndex + 1
            end
            if touchIndex == 1 then
                self.secondOldPos = nil
            end
            if SizeOfTable(self.touchArr) > 1 then
                self.multTouch = true
            else
                self.multTouch = false
            end
        end

        local px, py = G_getPx(self.touchedShapeview), G_getPy(self.touchedShapeview)
        local flag, showSlotIdx = self:isHasItemGridTouched(px + self.itemLayerX + self.boxW/2, py + self.itemLayerY - self.boxH/2)
        local rn, cn = self.topCfg[1], self.topCfg[2]
        local itemPosInfo = self.propSetInfo_clone[self.moveItemIdx]
        local oldGridId = (itemPosInfo[1]-1)*cn + itemPosInfo[2]
        
        if flag and showSlotIdx and showSlotIdx ~= oldGridId then
                
            local bx, by = math.ceil(showSlotIdx/cn), showSlotIdx%cn == 0 and cn or showSlotIdx%cn

            if itemPosInfo and itemPosInfo[3] and self:checkCanSet(itemPosInfo[3], bx, by, true) then
                self:refreshTouchedShape(showSlotIdx) 
            else
                self:refreshTouchedShape(oldGridId)
            end
        else
            if py + self.itemLayerY >= G_SH - 560 then
                self.moveItemIdx = nil

                local cjson=G_Json.encode(self.propSetInfo)
                G_setCache("slht_propSet_data"..self.vo.st,cjson)
                print("set_slht----222--_data", cjson)

                self:updateUI()
            else
                self:refreshTouchedShape(oldGridId)
            end            
        end

        local itemGridSp = self.itemGrid[showSlotIdx]
        if itemGridSp then
            local showPos = ccp(G_getPx(itemGridSp) - self.boxW/2, G_getPy(itemGridSp)+ self.boxH/2)
            self.touchedShapeview:setPosition(showPos)
        end
    else
        self:clearTouchData()
    end
end

function acSlhtTab1:formatLocalData()
    local str=G_getCache("slht_propSet_data"..self.vo.st)
    print("get_slht----1111---_data", str)

    if str==nil or str=="" then
    else            
        local propSetInfo = G_Json.decode(str) -- 一个物品一组，存左上角格子的id和物品下标
        self.propSetInfo = propSetInfo
        
        self.mapData = {}
        for k, v in pairs(propSetInfo) do
            if type(v) == "table"  then
                local gx, gy, itemIdx = v[1], v[2], v[3]
                local shapeType = acSlhtVoApi:getItemShapeType(itemIdx)
                local shapeCfg = shapeType == 0 and self.shapeShowCfg_spReward or self.shapeShowCfg[shapeType]

                if shapeCfg then
                    -- 某个格子上是不是有道具
                    local rNum, cNum = #shapeCfg, #shapeCfg[1] -- 几行几列
                    for bx = 1, rNum, 1 do
                        for by = 1, cNum, 1 do
                            local realX, realY = bx + gx - 1, by + gy - 1
                            if shapeCfg[bx][by] == 1 then
                                self.mapData[realX.."_"..realY] = k
                            elseif acSlhtVoApi:getBoxStatue(realX, realY) == -1 then
                                self.mapData[realX.."_"..realY] = -1
                            end
                        end
                    end
                end
            end

        end
    end
end

function acSlhtTab1:refreshTouchedShape(gridId)
    -- 格子
    local rn, cn = self.topCfg[1], self.topCfg[2]
    local bx, by = math.ceil(gridId/cn), gridId%cn == 0 and cn or gridId%cn

    local info = self.propSetInfo_clone[self.moveItemIdx] or {}
    info[1] = bx
    info[2] = by
    info[3] = info[3]
    self.propSetInfo[self.moveItemIdx] = info
    local cjson=G_Json.encode(self.propSetInfo)
    G_setCache("slht_propSet_data"..self.vo.st,cjson)
    -- print("set_slht----1111---_data", cjson, gridId)

    self.moveItemIdx = nil

    self:refreshRewardContent()
end

function acSlhtTab1:eventHandler(handler, fn, idx, cel)
    if fn == "numberOfCellsInTableView" then
        return 1
    elseif fn == "tableCellSizeForIndex" then
        return CCSizeMake(self.tvW, self.topCellH)
    elseif fn == "tableCellAtIndex" then
        local cell = CCTableViewCell:new()
        cell:autorelease()

        local boxInterval = 2

        -- 格子
        local rn, cn = self.topCfg[1], self.topCfg[2]
        for i = 1, rn, 1 do
            for ii = 1, cn, 1 do
                local bx, by = (ii-1)*self.boxW + 23.5, (i-1)*self.boxH + 23.5
                local boxSp = G_addSp(cell, ccp(bx, by), "ac_slht_gridBg1.png", {anchorCcp=ccp(0.5,0.5), childNum=0})

            end
        end

        -- 物品
        local itemInfo = FormatItem(self.itemCfg, nil, true)
        for k, v in pairs(itemInfo) do
            local posCfg = self.itemPosCfg[k]
            if posCfg then
                local px, py = (posCfg[2]-1)*self.boxW+1.5, self.topCellH - (posCfg[1]-1)*self.boxH-1.5
                local picStr
                if v.extend then
                    picStr = "ac_slht_shape_"..v.extend..".png"
                else
                    picStr = "ac_slht_shape_0.png"
                end
                
                local function bgTouch(tag)
                    if G_checkClickEnable(2000)==false then
                        do
                            return
                        end
                    else
                        base.setWaitTime=G_getCurDeviceMillTime()
                    end 
                    PlayEffect(audioCfg.mouseClick)

                    print("走这了吗、、、touch、、", G_getCurDeviceMillTime(), self.finishFlag, tag)
                    -- if self.finishFlag == false then
                    --     G_showTipsDialog("aaaa")
                    --     do return end
                    -- end

                    local num = acSlhtVoApi:getItemNumInTop(tag)
                    -- 倍数奖励只能一个
                    local setNum_double = 0
                    for idx, value in pairs(self.propSetInfo) do
                        if type(value) == "table" and value[3] then
                            if self.allItemInfo[value[3]] and self.allItemInfo[value[3]].type == "slht" and self.allItemInfo[value[3]].key == "p4" then
                                setNum_double = setNum_double + 1
                            end
                        end
                    end
                    if v.type == "slht" and v.key == "p4" and setNum_double > 0 then
                        G_showTipsDialog(getlocal("ac_slht_oneTip"))
                    elseif num > 0 then
                        print("走这了吗、、、G_showLoginLoading、、")
                        -- G_showLoginLoading()
                        self:setRewardArea(tag)
                        self:updateUI()
                    end
                end

                local shapeSp, shapeId = self:setShapeIcon(cell, ccp(px, py), k, true, bgTouch)                
                -- 剩余奖励数量
                if shapeSp then
                    local bgBeginX = 5
                    if shapeId == 0 then
                        bgBeginX = 50
                    elseif shapeId == 7 then
                        bgBeginX = 95
                    end
                    local tBgW = 42
                    local num = acSlhtVoApi:getItemNumInTop(k)
                    local numLen = string.len(num)
                    local numY = G_getH(shapeSp)-15
                    if shapeId == 3 then
                        numY = 15
                    end
                    if numLen == 1 then
                        G_addSp(shapeSp, ccp(bgBeginX + tBgW/2, numY), "ac_slht_num"..num..".png", {anchorCcp=ccp(0.5,0.5), childNum=2})
                    elseif numLen == 2 then
                        G_addSp(shapeSp, ccp(bgBeginX + tBgW/2, numY), "ac_slht_num"..string.sub(num, 1, 1)..".png", {anchorCcp=ccp(1,0.5), childNum=2})
                        G_addSp(shapeSp, ccp(bgBeginX + tBgW/2, numY), "ac_slht_num"..string.sub(num, 2, 2)..".png", {anchorCcp=ccp(0,0.5), childNum=2})
                    else
                        local numW = 0
                        for i = 1, numLen, 1 do
                            local picStr="ac_slht_num"..string.sub(num, i, i)..".png"
                            local sp2=G_addSp(shapeSp, ccp(numW + bgBeginX + 5, numY), picStr, {anchorCcp=ccp(0,0.5), childNum=2})
                            numW = numW + G_getW(sp2)
                        end
                        tBgW = math.max(numW + 10, 42)
                    end

                    local numBg = G_addScale9Sp(shapeSp, ccp(bgBeginX + tBgW/2, numY), "ac_slht_txtBg3.png", CCRect(21, 12, 1, 1), CCSizeMake(tBgW, 24), {anchorCcp=ccp(0.5, 0.5), childNum=1})
                end

            end

        end
        return cell
    elseif fn == "ccTouchBegan" then
        self.isMoved = false
        return true
    elseif fn == "ccTouchMoved" then
        self.isMoved = true
    elseif fn == "ccTouchEnded" then
    end
end

-- 奖励塞到奖励区域
function acSlhtTab1:setRewardArea(rIdx, bx, by)
    -- self.finishFlag = false
    local botCfg = acSlhtVoApi:getAcCfg("getBox")
    local rn, cn = botCfg[1], botCfg[2]

    if bx and by then
        if self:checkCanSet(rIdx, bx, by) then
            table.insert(self.propSetInfo, {bx, by, rIdx})
        end
    else
        local setFlag = false
        for bx = 1, rn, 1 do
            for by = 1, cn, 1 do
                if self:checkCanSet(rIdx, bx, by) then
                    table.insert(self.propSetInfo, {bx, by, rIdx})

                    setFlag = true
                    local cjson=G_Json.encode(self.propSetInfo)
                    G_setCache("slht_propSet_data"..self.vo.st,cjson)
                    print("走这了吗、、、1111、、、、")
                    -- self.finishFlag = true
                    -- G_cancleLoginLoading()
                    do break end
                elseif setFlag == false and bx == rn and by == cn then
                    -- self.finishFlag = true
                    print("走这了吗、、、2222、、、、")
                    -- G_cancleLoginLoading()
                end
            end
            if setFlag == true then
                do break end
            end
        end
    end
end

-- 奖励放回暂存区
function acSlhtTab1:setTop(itemIdx)
    if itemIdx and self.propSetInfo[itemIdx] then
        self.propSetInfo[itemIdx] = nil

        local cjson=G_Json.encode(self.propSetInfo)
        G_setCache("slht_propSet_data"..self.vo.st,cjson)

        self:updateUI()
    end
end


function acSlhtTab1:showSelect()
    if self ~= nil and self.selectNode ~= nil then
        self.selectNode:stopAllActions()
		self.selectNode:removeFromParentAndCleanup(true)
		self.selectNode = nil
	end
    local newLayerNum = self.layerNum + 2

	self.selectNode = CCNode:create()
    self.selectNode:setAnchorPoint(ccp(0.5, 0.5))
	self.selectNode:setPosition(ccp(G_SW/2, G_SH/2))
    self.selectNode:setContentSize(CCSizeMake(G_SW, G_SH))
	sceneGame:addChild(self.selectNode, newLayerNum)

    local function close()
        if self ~= nil and self.selectNode ~= nil then
            self.selectNode:stopAllActions()
            self.selectNode:removeFromParentAndCleanup(true)
            self.selectNode = nil
        end
    end
    local function nilFunc()
    end
    local touchDialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10, 10, 1, 1),nilFunc)
    touchDialogBg:setTouchPriority(-(newLayerNum-1)*20-1)
    touchDialogBg:setContentSize(CCSizeMake(G_VisibleSizeWidth,G_VisibleSizeHeight))
    touchDialogBg:setOpacity(100)
    touchDialogBg:setPosition(ccp(0,0))
    touchDialogBg:setAnchorPoint(ccp(0,0))
    self.selectNode:addChild(touchDialogBg,1)

    local checkBoxArr = {}

    local function touchFunc()

    end
    local infoBg = G_addSp(self.selectNode, ccp(80, G_SH-20),"ac_slht_selectBg.png",{anchorCcp=ccp(0, 1), childNum=1})
    -- 标题
    local tileLb = G_addWrapLb(infoBg, ccp(G_getW(infoBg)/2, G_getH(infoBg)-30), getlocal("ac_slht_choose"), G_getLS(20,16), G_getW(infoBg) - 20, {anchorCcp=ccp(0.5,0.5), childNum=2, lbType="center", lbTypeV="center"})
    -- 需要选择的奖励
    local function selectFunc(a, b, tag)
        if G_checkClickEnable()==false then
            do return end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end 
        PlayEffect(audioCfg.mouseClick)

        if self.selectRIdx == tag then
        else
            if G_isNull(checkBoxArr[self.selectRIdx]) == false then

                G_changeSprite(checkBoxArr[self.selectRIdx], "newUI_check_1.png")
            end
            self.selectRIdx = tag
            if G_isNull(checkBoxArr[self.selectRIdx]) == false then
                G_changeSprite(checkBoxArr[self.selectRIdx], "newUI_check_2.png")
            end
        end
    end


    local rTb = FormatItem(acSlhtVoApi:getAcCfg("cr"), nil, true)
    local iconW = 70
    local iconInterval = 12
    local beginX = (G_getW(infoBg) - ((#rTb)*iconW + (#rTb - 1)*iconInterval))/2
    for k, v in pairs(rTb) do
        -- 图标
        local icon = G_addItem(infoBg, newLayerNum, ccp(beginX+(k-1)*(iconW+iconInterval)+iconW/2, G_getH(infoBg)-90), iconW, v, {anchorCcp = ccp(0.5, 0.5),isShowNum=true,touchNum=2})
        -- 勾选按钮
        local spStr = k == self.selectRIdx and "newUI_check_2.png" or "newUI_check_1.png"
        local sp_sel = G_addSp(infoBg,ccp(G_getPx(icon), G_getPy(icon)-iconW/2-20),spStr,{layerNum = newLayerNum,callFun = selectFunc,touchNum=3,anchorCcp = ccp(0.5,0.5),tag = k})
        checkBoxArr[k] = sp_sel
    end

    -- 选择按钮
    local function choose()
        if G_checkClickEnable()==false then
            do return end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end 
        PlayEffect(audioCfg.mouseClick)

        local function callBack()
            close()
            self:updateUI()
        end

        acSlhtVoApi:chooseRwd(callBack, self.selectRIdx)
    end
    G_addBtn(infoBg,newLayerNum,ccp(G_getW(infoBg)/2, 45),getlocal("ac_etjtb_cktzd_btn"),"newUI_btn4.png","newUI_btn4.png",choose,{anchorCcp=ccp(0.5,0.5),touchNum=3,scale=0.8})
end

function acSlhtTab1:refreshTopContent()
    -- 暂存区物品数据
    self.itemInfo_top={}
    if self.tv then
        local recordPoint=self.tv:getRecordPoint()
	    self.tv:reloadData()
		self.tv:recoverToRecordPoint(recordPoint)
    else
        self.tvW, self.tvH, self.tvY = self.boxW*self.topCfg[2], 265, G_getH(self.bkg) - 460
        self.topCellH = self.boxH*self.topCfg[1]

        local function callBack(...)
            return self:eventHandler(...)
        end
        local hd = LuaEventHandler:createHandler(callBack)
        self.tv = LuaCCTableView:createWithEventHandler(hd, CCSizeMake(self.tvW, self.tvH), nil)
        self.tv:setTableViewTouchPriority(-(self.layerNum - 1) * 20 - 5)
        self.tv:setAnchorPoint(ccp(0, 0))
        self.tv:setPosition(130, self.tvY)
        self.tv:setMaxDisToBottomOrTop(120)
        self.bkg:addChild(self.tv, 2)

        local blockBg = G_addScale9Sp(self.bkg, ccp(0, self.tvY), "BlackAlphaBg.png",CCRect(10, 10, 1, 1), CCSizeMake(G_SW, G_SH), {anchorCcp=ccp(0, 1), layerNum=self.layerNum, touchNum=5, childNum=1, opacity=0})
    end
end

-- 奖励提取区域
function acSlhtTab1:refreshRewardContent()
    local botCfg = acSlhtVoApi:getAcCfg("getBox")
    local rn, cn = botCfg[1], botCfg[2]

    if self and G_isNull(self.boxLayer) == false then
        self.boxLayer:stopAllActions()
		self.boxLayer:removeFromParentAndCleanup(true)
		self.boxLayer = nil
    end
    self.boxLayer = CCLayer:create()
    self.boxLayer:setPosition(ccp(self.itemLayerX, self.itemLayerY))
    self.boxLayer:setContentSize(CCSizeMake(cn*self.boxW, rn*self.boxH))
    self.bgLayer:addChild(self.boxLayer, 3)

    local layerW, layerH = G_getW(self.boxLayer), G_getH(self.boxLayer)

    local lockBox = acSlhtVoApi:getAcCfg(lockBox)

    if G_checkCanRrefreshAfterRequest(self,{layerType="CCLayer"}) == true then
        -- 格子
        for i = 1, rn, 1 do
            for ii = 1, cn, 1 do
                local statue = acSlhtVoApi:getBoxStatue(i, ii)
                local boxId = (i-1)*cn + ii
                local bx, by = (ii-1)*self.boxW + 23.5, layerH - ((i-1)*self.boxH + 23.5)

                local boxPic = statue == 0 and "ac_slht_gridBg2.png" or "ac_slht_grid_unlock.png"
                local boxSp = G_addSp(self.boxLayer, ccp(bx, by), boxPic, {anchorCcp=ccp(0.5,0.5), childNum=0})

                self.itemGrid[boxId] = boxSp
                if statue == -1 then
                    boxSp:setVisible(false)
                end

            end
        end

        -- 解锁块
        local function unlockCallBack()
            self:refreshRewardContent()
            self:refreshItemNode()
        end
        local unlcokProp = acSlhtVoApi:getUnlockPropInfo()
        for i = 1, 2, 1 do
            local pCfg = i == 1 and acSlhtVoApi:getAcCfg("cBoxPos") or acSlhtVoApi:getAcCfg("gBoxPos")
            local costCfg = i == 1 and acSlhtVoApi:getAcCfg("cProp") or acSlhtVoApi:getAcCfg("cGem")
            for k = 1, #pCfg, 1 do
                local v = pCfg[k]
                local flag = acSlhtVoApi:checkUnlock(i, k)
                if flag == false then
                    -- 底框
                    local beginBox, endBox = v[1], v[#v]
                    local w, h = endBox[2] - beginBox[2] + 1, endBox[1] - beginBox[1] + 1

                    local posx, posy = (beginBox[2]+1-1)*self.boxW, layerH - ((beginBox[1]+1-1)*self.boxH)

                    local function unlockGrid(a, b, tag)
                        local useItemType = math.floor(tag/1000)
                        local idx = tag%1000

                        local costNum = useItemType == 1 and acSlhtVoApi:getAcCfg("cProp")[idx] or acSlhtVoApi:getAcCfg("cGem")[idx]

                        if useItemType == 1 then -- 道具
                            if acSlhtVoApi:getAcItemNum(unlcokProp.key) < costNum then
                                G_showTipsDialog(getlocal("ac_gpsj_lb8", {unlcokProp.name}))
                            else
                                local function sureFunc()
                                    acSlhtVoApi:unlockGrid(unlockCallBack, useItemType, idx)
                                end
                                smallDialog:showSureAndCancle("PanelHeaderPopup.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),sureFunc,getlocal("dialog_title_prompt"),getlocal("ac_slht_unlockArea",{costNum, unlcokProp.name}),nil,self.layerNum+1) 
                            end
                        else -- 钻石
                            local function confirmUnlock()
                                playerVoApi:setGems(playerVoApi:getGems()-costNum)
                                acSlhtVoApi:unlockGrid(unlockCallBack, useItemType, idx)
                            end
                            G_checkGem(costNum,getlocal("ac_slht_unlockArea",{costNum, getlocal("gem")}),self.layerNum,confirmUnlock)
                        end
                    end
                    local unlockBg = G_addScale9Sp(self.boxLayer, ccp(posx, posy), "ac_slht_shape_bg1.png", CCRect(22, 22, 1, 1), CCSizeMake(w*self.boxW, h*self.boxH), {anchorCcp=ccp(0, 1), childNum=3})

                    -- 消耗
                    local costBg = G_addSp(unlockBg, getCenterPoint(unlockBg), "ac_slht_txtBg2.png", {anchorCcp=ccp(0.5,0.5), childNum=0, tag = i*1000 + k, layerNum=self.layerNum, callFun=unlockGrid, touchNum=12})
                    local pic = i == 1 and unlcokProp.pic or "IconGold.png"
                    local sp = G_addSp(costBg, ccp(G_getW(costBg)/2, G_getH(costBg)/2), pic, {anchorCcp=ccp(1,0.5), childNum=1})
                    sp:setScale((G_getH(costBg)-2)/G_getH(sp))
                    G_addLb(costBg, ccp(G_getW(costBg)/2, G_getH(costBg)/2), " x"..costCfg[k], G_getLS(20, 18), {anchorCcp=ccp(0, 0.5), childNum=1})
                end
            end

        end
        -- 当前已经放置的物品
        local str=G_getCache("slht_propSet_data"..self.vo.st)
        print("get_slht----1111---_data", str)

        if str==nil or str=="" then
        else
            local allInfo = FormatItem(self.itemCfg, nil, true)
            
            self:formatLocalData()

            local doubleGridInfo = nil
            local doubleShapeIdx = nil
            self.doubleId = nil
            if self.propSetInfo and next(self.propSetInfo) then
                for k, v in pairs(self.propSetInfo) do
                    if type(v) == "table" then
                        local gridX, gridY, itemId = v[1], v[2], v[3] -- 格子下标从1开始
                        local px, py = (gridY-1)*self.boxW+1.5, layerH - (gridX-1)*self.boxH-1.5

                        local function setTop()
                            self:setTop(k)
                            return false
                        end
                        local shapeSp = self:setShapeIcon(self.boxLayer, ccp(px, py), itemId, nil, nil, true, setTop)
                        self.shapeSpTb[k] = shapeSp


                        -- 是不是双倍奖励
                        local p = allInfo[itemId]
                        if p.type == "slht" and p.key == "p4" then
                            doubleShapeIdx = k
                            doubleGridInfo = v
                        end
                    end
                end

                if doubleGridInfo then
                    local targetGridX, targetGridY = doubleGridInfo[1], doubleGridInfo[2] + 2
                    local flag, idx = self:checkHasItem(targetGridX, targetGridY)
                    if acSlhtVoApi:getBoxStatue(targetGridX, targetGridY) ~= -1 and idx and self.propSetInfo[idx] and self.propSetInfo[idx][3] then
                        self.doubleId = self.propSetInfo[idx][3]
                    end
                    if self.shapeSpTb[doubleShapeIdx] then
                        local sp = tolua.cast(self.shapeSpTb[doubleShapeIdx], "CCSprite")
                        if self.doubleId then -- 激活状态
                            G_addOneEff(sp, getCenterPoint(sp), 9, "ac_slht_eff_", {startIdx = 0, delay = 0.1, isblend = true, blendInfo = {GL_SRC_ALPHA, GL_ONE}, childNum = 3})
                        elseif sp:getChildByTag(111) then
                            local icon = tolua.cast(sp:getChildByTag(111), "CCSprite")
                            G_changeSprite(icon, "ac_slht_dark.png")
                        end
                    end

                end
            end
        end
    end
end

function acSlhtTab1:setShapeIcon(parent, pos, itemId, addChangeBtn, touchCall, isBot, itemTouch)
    local shapeId, v = acSlhtVoApi:getItemShapeType(itemId)
    local shapeSp
    -- local iconTouchNum = isBot == true and 11 or 1
    local iconTouchNum = 1
    if touchCall then
        local function bgTouch(a, b, tag)
            touchCall(tag)
        end
        shapeSp = G_addSp(parent, pos, "ac_slht_shape_"..shapeId..".png", {anchorCcp=ccp(0, 1), layerNum=self.layerNum, touchNum=3, tag=itemId, callFun=bgTouch, childNum=1})
    else
        shapeSp = G_addSp(parent, pos, "ac_slht_shape_"..shapeId..".png", {anchorCcp=ccp(0, 1), childNum=1})
    end
    -- 奖励图标
    local itemW = v.type == "slht" and 100 or math.min(G_getW(shapeSp), G_getH(shapeSp))
    if shapeId == 6 or shapeId == 7 then
        itemW = itemW*0.8
    end
    if v.type == "slht" and v.key == "p3" then
        local flag, idx = acSlhtVoApi:getChooseIdx()
        local choosePool = FormatItem(acSlhtVoApi:getAcCfg("cr"), nil, true)
        -- G_addItem(shapeSp, self.layerNum, getCenterPoint(shapeSp), itemW, choosePool[idx], {anchorCcp = ccp(0.5, 0.5),isShowNum=true,touchNum=iconTouchNum, isNoBg=true, numSize=16, callFun=itemTouch})
        local icon = G_addSp(shapeSp, getCenterPoint(shapeSp), choosePool[idx].pic, {anchorCcp = ccp(0.5, 0.5), childNum=1, tag=111})
        icon:setScale(itemW/G_getW(icon))
        G_addLb(shapeSp, ccp(G_getPx(icon)+itemW/2-5, G_getPy(icon)-itemW/2+5), "x"..choosePool[idx].num, 18, {anchorCcp=ccp(1, 0), childNum=2})
        -- 更换按钮
        local function changeR()
            if G_checkClickEnable()==false then
                do return end
            else
                base.setWaitTime=G_getCurDeviceMillTime()
            end 
            PlayEffect(audioCfg.mouseClick)

            self:showSelect()
        end
        if addChangeBtn then
            G_addSp(shapeSp, ccp(G_getW(shapeSp)-50, G_getH(shapeSp)), "ac_slht_btnChange.png", {anchorCcp=ccp(1, 1), childNum=1, layerNum=self.layerNum, touchNum=4, callFun=changeR})
        end
    else
        -- G_addItem(shapeSp, self.layerNum, getCenterPoint(shapeSp), itemW, v, {anchorCcp = ccp(0.5, 0.5),isShowNum=true,touchNum=iconTouchNum, isNoBg=true, numSize=16, callFun=itemTouch})
        local icon = G_addSp(shapeSp, getCenterPoint(shapeSp), v.pic, {anchorCcp = ccp(0.5, 0.5), childNum=1, tag=111})
        icon:setScale(itemW/G_getW(icon))
        local lbY = G_getPy(icon)-itemW/2+5
        if v.type == "slht" and v.key == "p4" then
            lbY = G_getPy(icon)-G_getH(icon)/2+5
        end
        G_addLb(shapeSp, ccp(G_getPx(icon)+itemW/2-5, lbY), "x"..v.num, 18, {anchorCcp=ccp(1, 0), childNum=2})
    end
    return shapeSp, shapeId
end

function acSlhtTab1:updateUI()
    if G_checkCanRrefreshAfterRequest(self,{layerType="CCLayer"}) == true then
        -- 暂存区
        self:refreshTopContent()
        -- 奖励区
        self:refreshRewardContent()
        -- 按钮
        self:refreshBtn()
        -- 道具
        self:refreshItemNode()
    end
end

function acSlhtTab1:tick()
    if self.doTick == true then
        self:refreshRedPoint()
    end
end