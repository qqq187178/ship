strategyCenterSmallDialog = smallDialog:new()

function strategyCenterSmallDialog:new()
    local nc = {}
    setmetatable(nc, self)
    self.__index = self
    return nc
end

function strategyCenterSmallDialog:showHeroDispatch(layerNum, titleStr, dispatchCallback)
	local sd = strategyCenterSmallDialog:new()
    -- sd:initHeroDispatch(layerNum, titleStr, dispatchCallback)
    sd:initNewHeroDispatch(layerNum, titleStr, dispatchCallback)
    return sd
end

--新版本将领派遣
function strategyCenterSmallDialog:initNewHeroDispatch(layerNum, titleStr, dispatchCallback)
    self.layerNum = layerNum
    self.isUseAmi = true

    self.dialogLayer = CCLayer:create()
    
    -- 非面板区域的阴影
    local touchDialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png", CCRect(10, 10, 1, 1), function()end)
    touchDialogBg:setTouchPriority( - (layerNum - 1) * 20 - 1)
    touchDialogBg:setContentSize(CCSizeMake(G_VisibleSizeWidth, G_VisibleSizeHeight))
    touchDialogBg:setAnchorPoint(ccp(0.5, 0.5))
    touchDialogBg:setPosition(ccp(G_VisibleSizeWidth / 2, G_VisibleSizeHeight / 2))
    self.dialogLayer:addChild(touchDialogBg)

    local function closeDialog()
        heroVoApi:clearTroops()
        self:close()
    end
    local openNum = strategyCenterVoApi:openExHeroListNum() + 1
    if openNum > 1 then
        self.bgSize = CCSizeMake(536, 1000)
    else
        self.bgSize = CCSizeMake(536, 900)
    end
   
    local function onClickClose()
        if G_checkClickEnable() == false then
            do return end
        else
            base.setWaitTime = G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)
        closeDialog()
    end
    local dialogBg, titleBg, titleLb, closeBtnItem, closeBtn = G_getNewDialogBg(self.bgSize, titleStr, 28, nil, self.layerNum, true, onClickClose, nil)
    self.bgLayer = dialogBg
    self.bgLayer:setContentSize(self.bgSize)
    self.bgLayer:setAnchorPoint(ccp(0.5, 0.5))
    self.bgLayer:setIsSallow(true)
    self.bgLayer:setPosition(ccp(G_VisibleSizeWidth / 2, G_VisibleSizeHeight / 2))
    self.dialogLayer:addChild(self.bgLayer, 2)

    self:show()
    sceneGame:addChild(self.dialogLayer, self.layerNum)

    local nameBg = LuaCCSprite:createWithSpriteFrameName("newUI_bkg24.png",function()end)
    -- nameBg:setContentSize(CCSizeMake(self.bgSize.width - 100, nameBg:getContentSize().height))
    nameBg:setAnchorPoint(ccp(0, 1))
    nameBg:setPosition(ccp(5, self.bgSize.height - 60))
    self.bgLayer:addChild(nameBg)
    local nameLabel = GetTTFLabel(getlocal("strategyCenter_everydayHero"), 22, true)
    nameLabel:setAnchorPoint(ccp(0, 0.5))
    nameLabel:setPosition(ccp(15, nameBg:getContentSize().height / 2))
    nameLabel:setColor(ccc3(254,194,54))
    nameBg:addChild(nameLabel)
 
    --将领
    local everydayHeroTb = strategyCenterVoApi:getHeroPool()
    if everydayHeroTb == nil then
        do return end
    end
    local needTotalNum = openNum * 3

    local everydayHeroTbTotal = {}
    for iii = 1, 3 do
        if iii <= openNum then
            local arr = everydayHeroTb[iii]
            if arr and next(arr) then
                for jjj = 1, 3 do
                    local hid = arr[jjj]
                    table.insert(everydayHeroTbTotal, hid)
                end
            end
        end
    end

    local heroIconSize = 80
    local heroPy = nameBg:getPositionY() - nameBg:getContentSize().height - 5
    local index = 1
    for i = 1, 2 do --最多上阵三组，显示两行
        local isbreak = false
        for j = 1, 5 do
            local hid = everydayHeroTbTotal[index]
            if hid then
                local heroIcon = heroVoApi:getHeroIcon(hid, nil, nil, nil, nil, nil, nil, {showAjt = false})
                heroIcon:setScale(heroIconSize / heroIcon:getContentSize().width)
                heroIcon:setAnchorPoint(ccp(0, 1))
                heroIcon:setPosition(ccp(nameBg:getPositionX() + 7 + (j - 1) * (heroIconSize + 17), heroPy ))
                self.bgLayer:addChild(heroIcon)
                heroIcon:setOpacity(0)
                local iconBg = G_addSp(heroIcon, ccp(G_getW(heroIcon) / 2, G_getH(heroIcon) / 2), "alien_stone_icon_bg.png", {childNum = -1,scale = 1.5,anchorCcp = ccp(0.5, 0.5)})

                G_addWrapLb(self.bgLayer, ccp(heroIcon:getPositionX() + heroIconSize / 2, heroIcon:getPositionY() - heroIconSize), getlocal(heroListCfg[hid].heroName),
                     G_getLS(19, 17), heroIconSize + 10 ,{ lbType = "center", fColor = ccc3(254,194,54), anchorCcp = ccp(0.5, 1)})

                index = index + 1
            else
                isbreak = true
                break
            end
        end
        heroPy = heroPy - heroIconSize - 60
        if isbreak then break end
    end
    heroPy = heroPy + 10

    local spaceLineSp = LuaCCSprite:createWithSpriteFrameName("sc_cutline.png",function()end)
    -- spaceLineSp:setContentSize(CCSizeMake(481, spaceLineSp:getContentSize().height))
    spaceLineSp:setPosition(ccp(self.bgSize.width / 2,  heroPy))
    self.bgLayer:addChild(spaceLineSp)

    local dispatchDescLb = GetTTFLabelWrap(getlocal("strategyCenter_newHeroDispatchDesc"), 22, CCSizeMake(481, 0), kCCTextAlignmentLeft, kCCVerticalTextAlignmentCenter)
    dispatchDescLb:setAnchorPoint(ccp(0.5, 1))
    dispatchDescLb:setPosition(ccp(self.bgSize.width / 2, spaceLineSp:getPositionY() - 20))
    self.bgLayer:addChild(dispatchDescLb)

    local rewardBg = LuaCCScale9Sprite:createWithSpriteFrameName("newUI_bkg6.png", CCRect(14, 14, 1, 1), function()end)
    rewardBg:setContentSize(CCSizeMake(481, 130))
    rewardBg:setAnchorPoint(ccp(0.5, 1))
    rewardBg:setPosition(ccp(self.bgSize.width / 2, dispatchDescLb:getPositionY() - dispatchDescLb:getContentSize().height - 20))
    self.bgLayer:addChild(rewardBg)
    local tempTitleLb = GetTTFLabel(getlocal("award"), G_isAsia() == false and 22 or 24, true)
    local rewardTitleBg, rewardTitleLb, rewardTitleLbHeight = G_createNewTitle({getlocal("award"), G_isAsia() == false and 22 or 24, ccc3(254,194,54)}, CCSizeMake(tempTitleLb:getContentSize().width + (G_isAsia() == false and 130 or 100), 0), nil, true, "Helvetica-bold")
    rewardTitleBg:setAnchorPoint(ccp(0.5, 0))
    rewardTitleBg:setPosition(rewardBg:getContentSize().width / 2, rewardBg:getContentSize().height - G_getH(rewardTitleBg))
    rewardBg:addChild(rewardTitleBg)
    rewardTitleLb:setColor(ccc3(254,194,54))
    local isMaxLv = strategyCenterVoApi:isMaxLevel(1)
    local multipleLb
    local rewardTb = strategyCenterVoApi:getHeroDispatchReward()
    local w = 80
    local rW, rH = G_getW(rewardBg), G_getH(rewardBg)
    local rewardLbPosY = rewardTitleBg:getPositionY() - 5
    local posXTb = G_getIconSequencePosx(2,w + 20,rW / 2,SizeOfTable(rewardTb))
    local rdLbArr = {}
    for k, v in pairs(rewardTb) do
        local itemIcon,acale,rdLbNum = G_addItem(rewardBg, self.layerNum + 2, ccp(posXTb[k],rH / 2 - 17), w, v, {anchorCcp=ccp(0.5,0.5),isShowNum=true})
        itemIcon:setTouchPriority( - (self.layerNum - 1) * 20 - 2)
        rdLbArr[k] = rdLbNum
        -- local rewardLb = GetTTFLabel(v.name .. "：" .. v.num, G_isAsia() and 22 or 18)
        -- local rewardLbPosX = 0
        -- if k % 2 == 0 then
        --     rewardLb:setAnchorPoint(ccp(1, 1))
        --     rewardLbPosX = rewardBg:getContentSize().width - 70
        -- else
        --     rewardLb:setAnchorPoint(ccp(0, 1))
        --     rewardLbPosX = 20
        --     if k > 1 then
        --         rewardLbPosY = rewardLbPosY - rewardLb:getContentSize().height - 5
        --     end
        -- end
        -- rewardLb:setPosition(ccp(rewardLbPosX, rewardLbPosY))
        -- rewardBg:addChild(rewardLb)
        -- if (not isMaxLv and k == 1) or (isMaxLv and k == 2) then
        --     multipleLb = GetTTFLabel("", G_isAsia() and 22 or 18, true)
        --     multipleLb:setAnchorPoint(ccp(0, 0.5))
        --     if k % 2 == 0 then
        --         multipleLb:setPosition(ccp(rewardLb:getPositionX() + 10, rewardLb:getPositionY() - rewardLb:getContentSize().height / 2))
        --     else
        --         multipleLb:setPosition(ccp(rewardLb:getPositionX() + rewardLb:getContentSize().width + 10, rewardLb:getPositionY() - rewardLb:getContentSize().height / 2))
        --     end
        --     multipleLb:setColor(G_ColorGreen)
        --     rewardBg:addChild(multipleLb)
        -- end
    end

    self.tmpHeroList = strategyCenterVoApi:getSHeroList()

    local isDispatchFunc = function ()
        local selectNum = 0
        local able = true
        for iii = 1, 3 do
            local tmpInfo = self.tmpHeroList[iii]
            if tmpInfo and next(tmpInfo) then
                for jjj = 1, 3 do
                    if tmpInfo[jjj] then
                        selectNum = selectNum + 1
                    end
                end
            end
            local size = SizeOfTable(tmpInfo)
            if tmpInfo and size > 0 and size < 3 then
                able = false
            end
        end
        if selectNum == 0 then
            return false
        else
            if selectNum % 3 == 0 and able then
                return true
            else
                return false
            end
        end
    end 

    local refreshDispatchLbFunc = function ( )
        if dispatchBtnLb then
            if isDispatchFunc() then --刷新派遣按钮状态
                local db = strategyCenterVoApi:getDispatchRewardDouble(self.tmpHeroList,everydayHeroTbTotal)  
                if db > 1 then
                    local rewardTb = strategyCenterVoApi:getHeroDispatchReward(db)
                    for key, value in pairs(rdLbArr) do
                        value:setString("x" .. rewardTb[key].num)
                    end
                end
                dispatchBtnLb:setString(getlocal("strategyCenter_dispatch")) -- "派遣"
            else
                local rewardTb = strategyCenterVoApi:getHeroDispatchReward()
                for key, value in pairs(rdLbArr) do
                    value:setString("x" .. rewardTb[key].num)
                end
                dispatchBtnLb:setString(getlocal("strategyCenter_shortcutDispatch")) -- "一键选择"
            end
        end
    end

    --一键派遣
    local function onClickDispatch(tag, obj)
        if G_checkClickEnable() == false then
            do return end
        else
            base.setWaitTime = G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)

        if isDispatchFunc() then
            strategyCenterVoApi:requestHeroDispatch(function()
                closeDialog()
                G_showTipsDialog(getlocal("strategyCenter_dispatchSuccess"))
                if type(dispatchCallback) == "function" then
                    dispatchCallback()
                end
            end, self.tmpHeroList)
        else --一键
            local heroList = heroVoApi:getHeroList()
            -- if SizeOfTable(heroList) < needTotalNum then --拥有的将领个数不够
            --     G_showTipsDialog(getlocal("strategyCenter_notDispatchTips2", {needTotalNum}))
            --     do return end
            -- end

            --清空已经选择的
            self.tmpHeroList = strategyCenterVoApi:getSHeroList()

            local dic = {} --已经上阵的
            for kkkk, vvvv in pairs(self.tmpHeroList) do
                if next(vvvv) then
                    for _, val in pairs(vvvv) do
                        dic[val] = true
                    end
                end
            end

            local recommend = { {}, {}, {} } --推荐里仍然可以选择的
            for index, arr in pairs(everydayHeroTb) do
                local subR = recommend[index]
                for __, vvv in pairs(arr) do
                    if not dic[vvv] then
                        subR[vvv] = true
                    end
                end
            end

            local canDic = {} --这里是可以选择上阵将领
            for kkk, vvv in pairs(heroList) do
                if not dic[vvv.hid] then
                    canDic[vvv.hid] = true
                end
            end
            -- dump(recommend,"recommend=>")
            -- dump(canDic,"canDic=>")

            for iii = 1, openNum do
                if self.tmpHeroList[iii] and next(self.tmpHeroList[iii]) then
                    --这行已经上阵了
                else
                    self.tmpHeroList[iii] = {}
                    local heroInfo = self.tmpHeroList[iii]
                    local subR = recommend[iii]
                    for jjj = 1, 3 do --找三个最优将领
                        for rHid, flag in pairs(subR) do
                            if flag and canDic[rHid] then
                                heroInfo[jjj] = rHid
                                canDic[rHid] = nil
                                subR[rHid] = nil
                                break
                            end
                        end
                    end
                end
            end

            -- dump(self.tmpHeroList, "self.tmpHeroList ===>2")
            --填空位
            for iii = 1, openNum do
                local heroInfo = self.tmpHeroList[iii]
                for jjj = 1, 3 do
                    if not heroInfo[jjj] then
                        for hid, flag in pairs(canDic) do
                            if flag then
                                heroInfo[jjj] = hid
                                canDic[hid] = nil
                                break
                            end
                        end
                    end
                end
            end

            for i, fruit in pairs(self.tmpHeroList) do -- 清空不成队伍的
                if SizeOfTable(fruit) < 3 then
                    self.tmpHeroList[i] = {}
                end
            end
            -- dump(self.tmpHeroList, "self.tmpHeroList ===>")

            if self.heroTv  then
                local recordPoint = self.heroTv:getRecordPoint()
                self.heroTv:reloadData()
                self.heroTv:recoverToRecordPoint(recordPoint)
            end
        end
        refreshDispatchLbFunc()
    end
    local dispatchBtnScale = 0.8
    local dispatchBtn = GetButtonItem("newUI_btn5.png", "newUI_btn5.png", "newUI_btn5.png", onClickDispatch, 11, getlocal("strategyCenter_shortcutDispatch"), (G_isAsia() and 24 or 20) / dispatchBtnScale, 10)
    dispatchBtn:setScale(dispatchBtnScale)
    dispatchBtn:setAnchorPoint(ccp(0.5, 0))
    dispatchBtn:setPosition(self.bgSize.width * 0.5 , 20)
    local dispatchMenu = CCMenu:createWithItem(dispatchBtn)
    dispatchMenu:setPosition(ccp(0, 0))
    dispatchMenu:setTouchPriority( - (self.layerNum - 1) * 20 - 4)
    self.bgLayer:addChild(dispatchMenu)
    dispatchBtnLb = tolua.cast(dispatchBtn:getChildByTag(10), "CCLabelTTF")


    local selectHeroFunc = function( row, col,heroPos )
        --选择将领
        require "luascript/script/game/scene/gamedialog/heroDialog/selectHeroDialog"
        selectHeroDialog:showselectHeroDialog(1, self.layerNum + 1, function(hid, productOrder)
            heroVoApi:setTroopsByPos(heroPos, hid, 1)
            if not self.tmpHeroList[row] then 
                self.tmpHeroList[row] = {}
            end
            self.tmpHeroList[row][col] = hid

            if multipleLb then
                local matchedCount = 0
                for k, att in pairs(self.tmpHeroList) do
                    if att and next(att) then
                        for kkk, vvv in pairs(att) do
                            for kk, vv in pairs(everydayHeroTb) do
                                if vvv == vv then
                                    matchedCount = matchedCount + 1
                                    break
                                end
                            end

                        end
                    end
                end

                local multiple = strategyCenterVoApi:getHeroDispatchExpMultiple(matchedCount)
                if multiple > 1 then
                    multipleLb:setString("x" .. tostring(multiple))
                else
                    multipleLb:setString("")
                end
            end

            if self.heroTv  then
                local recordPoint = self.heroTv:getRecordPoint()
                self.heroTv:reloadData()
                self.heroTv:recoverToRecordPoint(recordPoint)
            end
            refreshDispatchLbFunc()
        end)
    end

    local clearSelect = function( row, col, heroPos)
        if not self.tmpHeroList[row] then 
            self.tmpHeroList[row] = {}
        end
        self.tmpHeroList[row][col] = nil
        heroVoApi:deletTroopsByPos(heroPos, 1)
        if self.heroTv  then
            local recordPoint = self.heroTv:getRecordPoint()
            self.heroTv:reloadData()
            self.heroTv:recoverToRecordPoint(recordPoint)
        end
        refreshDispatchLbFunc()
    end

    --将领列表
    self.heroList = strategyCenterVoApi:getHeroList()
    local cellSize = CCSizeMake(self.bgSize.width, 112)
    local cellNum = 3 --固定的
    local tvHeight = rewardBg:getPositionY() - rewardBg:getContentSize().height - 20  - (G_getPy(dispatchBtn) + G_getH(dispatchBtn,true) + 20)
    local tvSize = CCSizeMake(cellSize.width, tvHeight )
    local tvpy = rewardBg:getPositionY() - rewardBg:getContentSize().height - 20 - tvSize.height
    local dispatchCount = strategyCenterVoApi:getHeroDispatchCount()
    self.heroTv = G_createTableView(tvSize, cellNum, cellSize, function(cell, cSize, idx, cellCount) 
        local index = idx + 1
        local heroInfo = self.heroList[index]

        -- local bg =  G_addSp(cell, ccp(cSize.width * 0.5, cSize.height * 0.5), "sci_teamBg.png", { anchorCcp = ccp(0.5, 0.5)})
        local bg =  LuaCCScale9Sprite:createWithSpriteFrameName("newUI_bkg1.png", CCRect(20, 20, 1, 1), function()end)
        bg:setContentSize(CCSizeMake(481,109))
        bg:setAnchorPoint(ccp(0.5, 0.5))
        bg:setPosition(ccp(cSize.width * 0.5, cSize.height * 0.5))
        cell:addChild(bg)
        local rankPic = "common_rank4Icon.png"
        local bgCenterY = G_getH(bg) * 0.5
        local numBg = G_addSp(bg, ccp( 42 + 20, bgCenterY), rankPic, {anchorCcp = ccp(0.5, 0.5)})
        G_addWrapLb(numBg, getCenterPoint(numBg), index, 20, 60, {anchorCcp=ccp(0.5, 0.5), lbType="center", lbTypeV="center"})
        
        --几个加号
        local beginX = G_getW(bg) * 0.5 - 75
        for i = 1, dispatchCount do
            local heroPos = idx * 3 + i
            local sHid = heroInfo.shero[i] --已经派遣的
            local rowInfo = self.tmpHeroList[index] or {}
           
            local cHid = rowInfo[i] --临时选择的
            local iconBg = G_addSp(bg, ccp(beginX, bgCenterY), "alien_stone_icon_bg.png", {scale = 0.7,anchorCcp = ccp(0, 0.5), layerNum = self.layerNum, callFun = function ( ... )
                if not heroInfo.unlock then return end
                if sHid then return end
                if not G_checkClickEnable() then
                    do return end
                else
                    base.setWaitTime = G_getCurDeviceMillTime()
                end
                PlayEffect(audioCfg.mouseClick)                

                if cHid then
                    clearSelect(index, i, heroPos)
                else
                    selectHeroFunc(index, i, heroPos)
                end
            end})
            local addPlus = G_addSp(iconBg, ccp(50,50), "newUI_plusBtn1.png", {anchorCcp = ccp(0.5, 0.5),opacity = 100})
           
            local createHeroHead = function ( hid )
                heroVoApi:setTroopsByPos(heroPos, hid, 1)
                local hVo = heroVoApi:getHeroByHid(hid)
                local heroIcon = heroVoApi:getHeroIcon(hVo.hid, hVo.productOrder)
                heroIcon:setScale( G_getW(iconBg) / heroIcon:getContentSize().width)
                heroIcon:setPosition(ccp(G_getW(iconBg) * 0.5, G_getH(iconBg) * 0.5 ))
                iconBg:addChild(heroIcon)
            end

            -- if SizeOfTable(rowInfo) == 3 then
                    --将领头像
                if sHid then
                    createHeroHead(sHid)
                else
                    if cHid then
                        createHeroHead(cHid)
                    end
                end
                if sHid or cHid then
                    addPlus:setVisible(false)
                end
            -- end
            beginX = beginX + G_getW(iconBg) + 5
        end

        if not heroInfo.unlock then  --没解锁标志
            G_addScale9Sp(bg, ccp( G_getW(bg) * 0.5, G_getH(bg) * 0.5), "comBlackMask.png", CCRect(3, 3, 1, 1), 
                    CCSizeMake( G_getW(bg) , G_getH(bg)),
                    {anchorCcp=ccp(0.5, 0.5), opacity = 150 } )
           
            -- local lockSp = G_addSp(bg, ccp( G_getW(bg) * 0.5, G_getH(bg) * 0.5), "military_getbg.png", { scale = 1.2, zorder = 1, anchorCcp = ccp(0.5, 0.5)})

            local lb = G_addWrapLb(bg, ccp(G_getW(bg) * 0.5, G_getH(bg) * 0.5), getlocal("strategyCenter_normal_tip", {heroInfo.unlocklevel} ), 
                            G_getLS(19,17), cellSize.width * 0.5,{fColor = G_ColorWhite, lbType = "center", anchorCcp = ccp(0.5, 0.5)})
            local px = G_getPx(lb) - G_getW(lb) * 0.5 
            G_addSp(bg, ccp(60, G_getH(bg) * 0.5 - 2), "newUI_lock.png", { anchorCcp = ccp(0.5, 0.5)})

        end

    end)
    self.heroTv:setAnchorPoint(ccp(0, 0))
    self.heroTv:setPosition(0, tvpy)
    self.heroTv:setMaxDisToBottomOrTop(0)
    self.heroTv:setTableViewTouchPriority(-(self.layerNum - 1) * 20 - 3)
    self.bgLayer:addChild(self.heroTv)

end

function strategyCenterSmallDialog:initHeroDispatch(layerNum, titleStr, dispatchCallback)
	-- self.layerNum = layerNum
    -- self.isUseAmi = true

    -- self.dialogLayer = CCLayer:create()
    
    -- -- 非面板区域的阴影
    -- local touchDialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png", CCRect(10, 10, 1, 1), function()end)
    -- touchDialogBg:setTouchPriority( - (layerNum - 1) * 20 - 1)
    -- touchDialogBg:setContentSize(CCSizeMake(G_VisibleSizeWidth, G_VisibleSizeHeight))
    -- touchDialogBg:setAnchorPoint(ccp(0.5, 0.5))
    -- touchDialogBg:setPosition(ccp(G_VisibleSizeWidth / 2, G_VisibleSizeHeight / 2))
    -- self.dialogLayer:addChild(touchDialogBg)

    -- local function closeDialog()
    -- 	heroVoApi:clearTroops()
    -- 	self:close()
    -- end
    -- self.bgSize = CCSizeMake(570, G_isAsia() and 650 or 700)
    -- local function onClickClose()
    --     if G_checkClickEnable() == false then
    --         do return end
    --     else
    --         base.setWaitTime = G_getCurDeviceMillTime()
    --     end
    --     PlayEffect(audioCfg.mouseClick)
    --     closeDialog()
    -- end
    -- local dialogBg, titleBg, titleLb, closeBtnItem, closeBtn = G_getNewDialogBg(self.bgSize, titleStr, 28, nil, self.layerNum, true, onClickClose, nil)
    -- self.bgLayer = dialogBg
    -- self.bgLayer:setContentSize(self.bgSize)
    -- self.bgLayer:setAnchorPoint(ccp(0.5, 0.5))
    -- self.bgLayer:setIsSallow(true)
    -- self.bgLayer:setPosition(ccp(G_VisibleSizeWidth / 2, G_VisibleSizeHeight / 2))
    -- self.dialogLayer:addChild(self.bgLayer, 2)

    -- self:show()
    -- sceneGame:addChild(self.dialogLayer, self.layerNum)

    -- local nameBg = LuaCCScale9Sprite:createWithSpriteFrameName("panelSubTitleBg.png", CCRect(105, 16, 1, 1), function()end)
    -- nameBg:setContentSize(CCSizeMake(self.bgSize.width - 100, nameBg:getContentSize().height))
    -- nameBg:setAnchorPoint(ccp(0, 1))
    -- nameBg:setPosition(ccp(20, self.bgSize.height - 80))
    -- self.bgLayer:addChild(nameBg)
    -- local nameLabel = GetTTFLabel(getlocal("strategyCenter_everydayHero"), 22, true)
    -- nameLabel:setAnchorPoint(ccp(0, 0.5))
    -- nameLabel:setPosition(ccp(15, nameBg:getContentSize().height / 2))
    -- nameLabel:setColor(ccc3(254,194,54))
    -- nameBg:addChild(nameLabel)
    -- local everydayHeroTb = strategyCenterVoApi:getHeroPool()
    -- if everydayHeroTb == nil then
    -- 	do return end
    -- end
    -- local heroIconSize = 100
    -- for k, hid in pairs(everydayHeroTb) do
    -- 	local heroIcon = heroVoApi:getHeroIcon(hid, nil, nil, nil, nil, nil, nil, {showAjt = false})
    -- 	heroIcon:setScale(heroIconSize / heroIcon:getContentSize().width)
    -- 	heroIcon:setAnchorPoint(ccp(0, 1))
    -- 	heroIcon:setPosition(ccp(nameBg:getPositionX() + 15 + (k - 1) * (heroIconSize + 35), nameBg:getPositionY() - nameBg:getContentSize().height - 5))
    -- 	self.bgLayer:addChild(heroIcon)
    -- 	local heroNameLb = GetTTFLabel(getlocal(heroListCfg[hid].heroName), 22)
    -- 	heroNameLb:setAnchorPoint(ccp(0.5, 1))
    -- 	heroNameLb:setPosition(ccp(heroIcon:getPositionX() + heroIconSize / 2, heroIcon:getPositionY() - heroIconSize))
    -- 	heroNameLb:setColor(ccc3(254,194,54))
    -- 	self.bgLayer:addChild(heroNameLb)
    -- end

    -- local spaceLineSp = LuaCCScale9Sprite:createWithSpriteFrameName("new_cutline.png", CCRect(26, 0, 2, 6), function()end)
	-- spaceLineSp:setContentSize(CCSizeMake(self.bgSize.width - 40, spaceLineSp:getContentSize().height))
	-- spaceLineSp:setPosition(ccp(self.bgSize.width / 2, nameBg:getPositionY() - nameBg:getContentSize().height - heroIconSize - 50))
	-- self.bgLayer:addChild(spaceLineSp)

	-- local dispatchDescLb = GetTTFLabelWrap(getlocal("strategyCenter_newHeroDispatchDesc"), 22, CCSizeMake(self.bgSize.width - 60, 0), kCCTextAlignmentLeft, kCCVerticalTextAlignmentCenter)
	-- dispatchDescLb:setAnchorPoint(ccp(0.5, 1))
	-- dispatchDescLb:setPosition(ccp(self.bgSize.width / 2, spaceLineSp:getPositionY() - 20))
	-- self.bgLayer:addChild(dispatchDescLb)

	-- local rewardBg = LuaCCScale9Sprite:createWithSpriteFrameName("rewardPanelBg3.png", CCRect(19, 19, 2, 2), function()end)
	-- rewardBg:setContentSize(CCSizeMake(self.bgSize.width - 40, 130))
	-- rewardBg:setAnchorPoint(ccp(0.5, 1))
	-- rewardBg:setPosition(ccp(self.bgSize.width / 2, dispatchDescLb:getPositionY() - dispatchDescLb:getContentSize().height - 20))
	-- self.bgLayer:addChild(rewardBg)
	-- local tempTitleLb = GetTTFLabel(getlocal("award"), G_isAsia() == false and 22 or 24, true)
	-- local rewardTitleBg, rewardTitleLb, rewardTitleLbHeight = G_createNewTitle({getlocal("award"), G_isAsia() == false and 22 or 24, ccc3(254,194,54)}, CCSizeMake(tempTitleLb:getContentSize().width + (G_isAsia() == false and 130 or 100), 0), nil, true, "Helvetica-bold")
    -- rewardTitleBg:setAnchorPoint(ccp(0.5, 0))
    -- rewardTitleBg:setPosition(rewardBg:getContentSize().width / 2, rewardBg:getContentSize().height - rewardTitleLbHeight - 10)
    -- rewardBg:addChild(rewardTitleBg)
    -- local isMaxLv = strategyCenterVoApi:isMaxLevel(1)
    -- local multipleLb
    -- local rewardTb = strategyCenterVoApi:getHeroDispatchReward()
    -- local rewardLbPosY = rewardTitleBg:getPositionY() - 5
    -- for k, v in pairs(rewardTb) do
    -- 	local rewardLb = GetTTFLabel(v.name .. "：" .. v.num, G_isAsia() and 22 or 18)
    -- 	local rewardLbPosX = 0
    -- 	if k % 2 == 0 then
    -- 		rewardLb:setAnchorPoint(ccp(1, 1))
    -- 		rewardLbPosX = rewardBg:getContentSize().width - 70
    -- 	else
    -- 		rewardLb:setAnchorPoint(ccp(0, 1))
    -- 		rewardLbPosX = 20
    -- 		if k > 1 then
    -- 			rewardLbPosY = rewardLbPosY - rewardLb:getContentSize().height - 5
    -- 		end
    -- 	end
    -- 	rewardLb:setPosition(ccp(rewardLbPosX, rewardLbPosY))
    -- 	rewardBg:addChild(rewardLb)
    -- 	if (not isMaxLv and k == 1) or (isMaxLv and k == 2) then
    -- 		multipleLb = GetTTFLabel("", G_isAsia() and 22 or 18, true)
    -- 		multipleLb:setAnchorPoint(ccp(0, 0.5))
    -- 		if k % 2 == 0 then
    -- 			multipleLb:setPosition(ccp(rewardLb:getPositionX() + 10, rewardLb:getPositionY() - rewardLb:getContentSize().height / 2))
    -- 		else
    -- 			multipleLb:setPosition(ccp(rewardLb:getPositionX() + rewardLb:getContentSize().width + 10, rewardLb:getPositionY() - rewardLb:getContentSize().height / 2))
    -- 		end
    -- 		multipleLb:setColor(G_ColorGreen)
    -- 		rewardBg:addChild(multipleLb)
    -- 	end
    -- end

    -- local dispatchCount = strategyCenterVoApi:getHeroDispatchCount()
    -- local selectedHeroTb = {}
    -- local iconBgTb = {}
    -- local dispatchBtnLb
    -- for i = 1, dispatchCount do
	--     local iconBg = LuaCCScale9Sprite:createWithSpriteFrameName("newUI_bkg6.png", CCRect(14, 14, 1, 1), function()
	--     	if selectedHeroTb[i] then
	--     		local heroIcon = tolua.cast(selectedHeroTb[i].heroIcon, "CCSprite")
	--     		if heroIcon then
	--     			heroIcon:removeFromParentAndCleanup(true)
	--     		end
	--     		heroVoApi:deletTroopsByPos(i, 1)
	--     		selectedHeroTb[i] = nil
	--     		if dispatchBtnLb then
	--     			dispatchBtnLb:setString(getlocal("strategyCenter_shortcutDispatch"))
	--     		end
	--     		if multipleLb then
	--     			local matchedCount = 0
	-- 	    		for k, v in pairs(selectedHeroTb) do
	-- 	    			for kk, vv in pairs(everydayHeroTb) do
	-- 	    				if v.hid == vv then
	-- 	    					matchedCount = matchedCount + 1
	-- 	    					break
	-- 	    				end
	-- 	    			end
	-- 	    		end
	--         		local multiple = strategyCenterVoApi:getHeroDispatchExpMultiple(matchedCount)
	--         		if multiple > 1 then
	--         			multipleLb:setString("x" .. tostring(multiple))
	--         		else
	--         			multipleLb:setString("")
	--         		end
	--         	end
	--     		do return end
	--     	end
	--     	require "luascript/script/game/scene/gamedialog/heroDialog/selectHeroDialog"
	--     	selectHeroDialog:showselectHeroDialog(1, self.layerNum + 1, function(hid, productOrder)
	--     		heroVoApi:setTroopsByPos(i, hid, 1)
	--     		local heroIcon = heroVoApi:getHeroIcon(hid, productOrder)
	--     		heroIcon:setScale(iconBgTb[i]:getContentSize().width / heroIcon:getContentSize().width)
	--     		heroIcon:setPosition(ccp(iconBgTb[i]:getContentSize().width / 2, iconBgTb[i]:getContentSize().height / 2))
	--     		iconBgTb[i]:addChild(heroIcon)
	--     		selectedHeroTb[i] = {hid = hid, heroIcon = heroIcon}
	--     		if dispatchBtnLb and SizeOfTable(selectedHeroTb) == dispatchCount then
	--     			dispatchBtnLb:setString(getlocal("strategyCenter_dispatch"))
	--     		end
	--     		if multipleLb then
	--     			local matchedCount = 0
	-- 	    		for k, v in pairs(selectedHeroTb) do
	-- 	    			for kk, vv in pairs(everydayHeroTb) do
	-- 	    				if v.hid == vv then
	-- 	    					matchedCount = matchedCount + 1
	-- 	    					break
	-- 	    				end
	-- 	    			end
	-- 	    		end
	--         		local multiple = strategyCenterVoApi:getHeroDispatchExpMultiple(matchedCount)
	--         		if multiple > 1 then
	--         			multipleLb:setString("x" .. tostring(multiple))
	--         		else
	--         			multipleLb:setString("")
	--         		end
	--         	end
	--     	end)
	-- 	end)
	-- 	iconBg:setContentSize(CCSizeMake(90, 90))
	-- 	iconBg:setTouchPriority( - (self.layerNum - 1) * 20 - 4)
	-- 	iconBg:setAnchorPoint(ccp(0, 1))
	-- 	iconBg:setPosition(ccp(35 + (i - 1) * (iconBg:getContentSize().width + 25), rewardBg:getPositionY() - rewardBg:getContentSize().height - 20))
	-- 	self.bgLayer:addChild(iconBg)
	-- 	local addSp = CCSprite:createWithSpriteFrameName("believerAddBtn.png")
	-- 	addSp:setPosition(iconBg:getContentSize().width / 2, iconBg:getContentSize().height / 2)
	-- 	iconBg:addChild(addSp)
	-- 	iconBgTb[i] = iconBg
	-- end
	-- local function onClickDispatch(tag, obj)
	-- 	if G_checkClickEnable() == false then
    --         do return end
    --     else
    --         base.setWaitTime = G_getCurDeviceMillTime()
    --     end
    --     PlayEffect(audioCfg.mouseClick)
    --     local hidTb, hidTbSize = {}, 0
    --     for k, v in pairs(selectedHeroTb) do
    --     	table.insert(hidTb, v.hid)
    --     	hidTbSize = hidTbSize + 1
    --     end
    --     if hidTbSize == dispatchCount then --派遣
    --     	strategyCenterVoApi:requestHeroDispatch(function()
    --     		closeDialog()
    --     		G_showTipsDialog(getlocal("strategyCenter_dispatchSuccess"))
    --     		if type(dispatchCallback) == "function" then
    --     			dispatchCallback()
    --     		end
    --     	end, hidTb)
    --     else --一键选择
    --     	local heroList = heroVoApi:getHeroList()
    --     	if SizeOfTable(heroList) < 3 then
    --     		G_showTipsDialog(getlocal("strategyCenter_notDispatchTips"))
    --     		do return end
    --     	end
    --     	for k, v in pairs(selectedHeroTb) do
    --     		local heroIcon = tolua.cast(v.heroIcon, "CCSprite")
    --     		if heroIcon then
    --     			heroIcon:removeFromParentAndCleanup(true)
    --     		end
    --     		selectedHeroTb[k] = nil
    --     	end
    --     	selectedHeroTb = nil
    --     	selectedHeroTb = {}
    --     	local selectedHeroCount = 0
    --     	for k, v in pairs(heroList) do
    --     		for kk, vv in pairs(everydayHeroTb) do
    --     			if v.hid == vv then
    --     				table.insert(selectedHeroTb, {vo = v})
    --     				selectedHeroCount = selectedHeroCount + 1
    --     				break
    --     			end
    --     		end
    --     		if selectedHeroCount == dispatchCount then
    --     			break
    --     		end
    --     	end
    --     	if multipleLb then
    --     		local multiple = strategyCenterVoApi:getHeroDispatchExpMultiple(selectedHeroCount)
    --     		if multiple > 1 then
    --     			multipleLb:setString("x" .. tostring(multiple))
    --     		end
    --     	end
    --     	for k, iconBg in pairs(iconBgTb) do
    --     		if selectedHeroTb[k] == nil then
    --     			local defHeroVo
    --     			for kk, vv in pairs(heroList) do
    --     				local isEquality = false
    --     				for kkk, vvv in pairs(selectedHeroTb) do
    --     					if vv.hid == vvv.hid then
    --     						isEquality = true
    --     						break
    --     					end
    --     				end
    --     				if not isEquality then
    --     					defHeroVo = vv
    --     					break
    --     				end
    --     			end
    --     			if defHeroVo then
    --     				selectedHeroTb[k] = {vo = defHeroVo}
    --     			end
    --     		end
    --     		if selectedHeroTb[k] then
	--         		local heroVoData = selectedHeroTb[k].vo
	--         		if heroVoData then
	-- 	        		local heroIcon = heroVoApi:getHeroIcon(heroVoData.hid, heroVoData.productOrder)
	-- 		    		heroIcon:setScale(iconBg:getContentSize().width / heroIcon:getContentSize().width)
	-- 		    		heroIcon:setPosition(ccp(iconBg:getContentSize().width / 2, iconBg:getContentSize().height / 2))
	-- 		    		iconBg:addChild(heroIcon)
	-- 		    		selectedHeroTb[k].hid = heroVoData.hid
	-- 		    		selectedHeroTb[k].heroIcon = heroIcon
	-- 		    		heroVoApi:setTroopsByPos(k, heroVoData.hid, 1)
	-- 		    	end
	-- 		    end
    --     	end
    --     	if dispatchBtnLb then
    -- 			dispatchBtnLb:setString(getlocal("strategyCenter_dispatch"))
    -- 		end
    --     end
	-- end
	-- local dispatchBtnScale = 0.8
	-- local dispatchBtn = GetButtonItem("newUI_btn3.png", "newUI_btn3.png", "newUI_btn3.png", onClickDispatch, 11, getlocal("strategyCenter_shortcutDispatch"), (G_isAsia() and 24 or 20) / dispatchBtnScale, 10)
	-- dispatchBtn:setScale(dispatchBtnScale)
	-- dispatchBtn:setAnchorPoint(ccp(1, 0.5))
	-- dispatchBtn:setPosition(self.bgSize.width - 35, rewardBg:getPositionY() - rewardBg:getContentSize().height - 20 - 90 / 2)
	-- local dispatchMenu = CCMenu:createWithItem(dispatchBtn)
	-- dispatchMenu:setPosition(ccp(0, 0))
	-- dispatchMenu:setTouchPriority( - (self.layerNum - 1) * 20 - 4)
	-- self.bgLayer:addChild(dispatchMenu)
	-- dispatchBtnLb = tolua.cast(dispatchBtn:getChildByTag(10), "CCLabelTTF")
end

function strategyCenterSmallDialog:showSkillDetails(layerNum, titleStr, skillId, upgradeCallback)
	local sd = strategyCenterSmallDialog:new()
    sd:initSkillDetails(layerNum, titleStr, skillId, upgradeCallback)
    return sd
end

--基础战略 技能详情
function strategyCenterSmallDialog:initSkillDetails(layerNum, titleStr, skillId, upgradeCallback)
	self.layerNum = layerNum
    self.isUseAmi = true

    self.dialogLayer = CCLayer:create()
    
    -- 非面板区域的阴影
    local touchDialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png", CCRect(10, 10, 1, 1), function()end)
    touchDialogBg:setTouchPriority( - (layerNum - 1) * 20 - 1)
    touchDialogBg:setContentSize(CCSizeMake(G_VisibleSizeWidth, G_VisibleSizeHeight))
    touchDialogBg:setAnchorPoint(ccp(0.5, 0.5))
    touchDialogBg:setPosition(ccp(G_VisibleSizeWidth / 2, G_VisibleSizeHeight / 2))
    self.dialogLayer:addChild(touchDialogBg)

    local function closeDialog()
    	self:close()
    end
    self.bgSize = CCSizeMake(536, 707)
    local function onClickClose()
        if G_checkClickEnable() == false then
            do return end
        else
            base.setWaitTime = G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)
        closeDialog()
    end
    local dialogBg, titleBg, titleLb, closeBtnItem, closeBtn = G_getNewDialogBg(self.bgSize, titleStr, 28, nil, self.layerNum, true, onClickClose, nil)
    self.bgLayer = dialogBg
    self.bgLayer:setContentSize(self.bgSize)
    self.bgLayer:setAnchorPoint(ccp(0.5, 0.5))
    self.bgLayer:setIsSallow(true)
    self.bgLayer:setPosition(ccp(G_VisibleSizeWidth / 2, G_VisibleSizeHeight / 2))
    self.dialogLayer:addChild(self.bgLayer, 2)

    self:show()
    sceneGame:addChild(self.dialogLayer, self.layerNum)

    local skillCfgData = strategyCenterVoApi:getSkillCfgData(skillId)
    if skillCfgData == nil then
    	do return end
    end
    local skillLevel = strategyCenterVoApi:getSkillLevel(skillId)

    local nameBg = LuaCCSprite:createWithSpriteFrameName("newUI_bkg24.png",function()end)
    -- nameBg:setContentSize(CCSizeMake(self.bgSize.width - 100, nameBg:getContentSize().height))
    nameBg:setAnchorPoint(ccp(0, 0))
    nameBg:setPosition(ccp(5, self.bgSize.height - 95))
    self.bgLayer:addChild(nameBg)
    local nameStr = getlocal(skillCfgData.skillName) .. " " .. getlocal("fightLevel", {skillLevel})
    local nameLabel = GetTTFLabel(nameStr, 22, true)
    nameLabel:setAnchorPoint(ccp(0, 0.5))
    nameLabel:setPosition(ccp(25, nameBg:getContentSize().height / 2))
    nameLabel:setColor(ccc3(254,194,54))
    nameBg:addChild(nameLabel)   

    local maxLv = G_addLb(nameBg,ccp(self.bgSize.width - 20,nameBg:getContentSize().height / 2),getlocal("strategyCenter_skill_maxLv",{skillCfgData.gradeMax}),G_getLS(22,20),{anchorCcp = ccp(1,0.5),fColor = ccc3(99,138,152)})

    local skillIcon = CCSprite:createWithSpriteFrameName(skillCfgData.icon)
    skillIcon:setAnchorPoint(ccp(0, 1))
    skillIcon:setPosition(ccp(nameBg:getPositionX() + 5, nameBg:getPositionY() - 15))
    self.bgLayer:addChild(skillIcon)

    local skillDescLbFontSize = G_getLS(20, 18)

    local conditionTb = strategyCenterVoApi:getSkillUpgradeCondition(skillId, skillLevel)


    local function refreshSkillDesc()
        if self.descTv and tolua.cast(self.descTv, "CCTableView") then
            self.descTv:removeFromParentAndCleanup(true)
            self.descTv = nil
        end
        local curDesc, nextDesc = getlocal("plane_skill_current_text") .. strategyCenterVoApi:getSkillDesc(skillId, skillLevel), ""
        if conditionTb == 0 then
            nextDesc = getlocal("decorateMax")
        else
            nextDesc = getlocal("plane_skill_upgrade_text") .. strategyCenterVoApi:getSkillDesc(skillId, skillLevel + 1)
        end
        local descTb = {{curDesc}, {nextDesc}}
        local descTv = G_LabelTableViewNew(CCSizeMake(self.bgSize.width - G_getW(skillIcon) - 60, G_getH(skillIcon)), descTb, skillDescLbFontSize, kCCTextAlignmentLeft, G_ColorWhite, 15)
        descTv:setAnchorPoint(ccp(0, 0))
        descTv:setTableViewTouchPriority(-(self.layerNum - 1) * 20 - 3)
        descTv:setMaxDisToBottomOrTop(80)
        descTv:setPosition(ccp(G_getPx(skillIcon) + G_getW(skillIcon) + 10, G_getPy(skillIcon) - G_getH(skillIcon)))
        self.bgLayer:addChild(descTv)

        self.descTv = descTv
    end

    local conditionTbSize = SizeOfTable((conditionTb == 0) and {} or conditionTb)
    local isCanUpgrade = true
    local conditionBg = LuaCCScale9Sprite:createWithSpriteFrameName("newUI_bkg6.png", CCRect(15, 15, 2, 2), function()end)
    conditionBg:setContentSize(CCSizeMake(524,380))
    conditionBg:setAnchorPoint(ccp(0.5, 1))
    conditionBg:setPosition(ccp(268,self.bgSize.height - (self.bgSize.height - 483)))
    self.bgLayer:addChild(conditionBg)
    -- G_addSp(conditionBg,ccp(524 / 2,380),"sc_title_xs.png",{anchorCcp=ccp(0.5,1)})
    local tempTitleLb = GetTTFLabel(getlocal("plane_skill_condition_text"), G_isAsia() == false and 22 or 24, true)
	local conditionTitleBg, conditionTitleLb, conditionTitleLbHeight = G_createNewTitle({getlocal("plane_skill_condition_text"), G_isAsia() == false and 22 or 24, ccc3(254,194,54)}, CCSizeMake(tempTitleLb:getContentSize().width + (G_isAsia() == false and 130 or 100), 0), nil, true, "Helvetica-bold")
    conditionTitleBg:setAnchorPoint(ccp(0.5, 0))
    conditionTitleBg:setPosition(conditionBg:getContentSize().width / 2, conditionBg:getContentSize().height - G_getH(conditionTitleBg))
    conditionBg:addChild(conditionTitleBg)
    -- conditionTitleLb:setColor(ccc3(254,194,54))

    local descFontSize = G_getLS(22, 20)
    local conditionTvSize = CCSizeMake(conditionBg:getContentSize().width - 20, conditionBg:getContentSize().height - conditionTitleLbHeight - 20)
    local conditionTv = G_createTableView(conditionTvSize, function() return conditionTbSize end, CCSizeMake(conditionTvSize.width, 65), function(cell, cellSize, idx, cellNum)
    	local data = conditionTb[idx + 1]
    	if data == nil then
    		do return end
    	end
    	local flag = false
    	if data.key == 1 then --需要消耗的技能点
    		local skillPoint = strategyCenterVoApi:getSkillPoint(skillCfgData.tabType)
    		local tempStr = ""
    		if skillCfgData.tabType == 1 then
    			tempStr = getlocal("strategyCenter_basics")
    		elseif skillCfgData.tabType == 2 then
    			tempStr = getlocal("strategyCenter_peakedness")
    		end
            local colorTb = {nil, G_ColorRed, nil}
    		-- local spLabel = GetTTFLabel(getlocal("strategyCenter_skillUpgradeCostTips1", {tempStr, skillPoint, data.value}), 22)
    		-- spLabel:setAnchorPoint(ccp(0, 0.5))
    		-- spLabel:setPosition(ccp(10, cellSize.height / 2))
    		-- cell:addChild(spLabel)
    		if skillPoint >= data.value then
    			flag = true
                colorTb = {}
    		end

            local desStr = getlocal("strategyCenter_newSkillUpgradeCostTips1", {tempStr, skillPoint, data.value})
            local lb, height = G_getRichTextLabel(desStr, colorTb, descFontSize, cellSize.width * 0.7, 
                                        kCCTextAlignmentLeft, kCCVerticalTextAlignmentTop, 2, fasle)
            lb:setAnchorPoint(ccp(0, 1))
            lb:setPosition(10, cellSize.height * 0.5 + height * 0.5)
            cell:addChild(lb)

    	elseif data.key == 2 then --需要消耗的道具
    		local itemData = FormatItem(data.value)[1]
    		if itemData then
    			local itemIconSize = cellSize.height - 30
    			local itemIcon, scale = G_getItemIcon(itemData, 100, true, self.layerNum, function()
    				-- G_showNewPropInfo(self.layerNum + 1, true, true, nil, itemData, nil, nil, nil, nil, true)
    			end)
	            itemIcon:setScale(itemIconSize / itemIcon:getContentSize().height)
	            scale = itemIcon:getScale()
	            itemIcon:setTouchPriority( - (self.layerNum - 1) * 20 - 2)
	            itemIcon:setAnchorPoint(ccp(0, 0.5))
	            itemIcon:setPosition(10, cellSize.height / 2)
	            cell:addChild(itemIcon, 1)
                local num = itemData.num
	            local ownNum = bagVoApi:getItemNumId(itemData.id)
                if itemData.key == "exp3" or itemData.key == "exp4" then
                    local type = itemData.key == "exp3" and 1 or 2
                    ownNum = strategyCenterVoApi:getSkillPoint(type)
                    num = data.denum
                end
	            local itemOwnNumLb = GetTTFLabel(tostring(ownNum), descFontSize)
                
	            local itemNeedNumLb = GetTTFLabel("/" .. num, descFontSize)
	            if ownNum < num then
	            	itemOwnNumLb:setColor(G_ColorRed)
	            else
	            	flag = true
	            end
	            itemOwnNumLb:setAnchorPoint(ccp(0, 0.5))
	            itemOwnNumLb:setPosition(ccp(itemIcon:getPositionX() + itemIconSize + 5, cellSize.height * 0.5))
	            cell:addChild(itemOwnNumLb)
	            itemNeedNumLb:setAnchorPoint(ccp(0, 0.5))
	            itemNeedNumLb:setPosition(ccp(itemOwnNumLb:getPositionX() + itemOwnNumLb:getContentSize().width, itemOwnNumLb:getPositionY()))
	            cell:addChild(itemNeedNumLb)
    		end
    	elseif data.key == 3 then --需要已使用掉的基础技能点
    		local costSkillPoint = strategyCenterVoApi:getCostSkillPoint(1)
            local colorTb = {nil, G_ColorRed, nil}
    		if costSkillPoint >= data.value then
    			flag = true
                colorTb = {}
    		end

            local desStr = getlocal("strategyCenter_newSkillUpgradeCostTips2", {costSkillPoint, data.value})
            local lb, height = G_getRichTextLabel(desStr, colorTb, descFontSize, cellSize.width * 0.7, 
                                        kCCTextAlignmentLeft, kCCVerticalTextAlignmentTop, 2, false)
            lb:setAnchorPoint(ccp(0, 1))
            lb:setPosition(10, cellSize.height * 0.5 + height * 0.5)
            cell:addChild(lb)
    	elseif data.key == 4 then --需要已使用掉的巅峰技能点
    		local costSkillPoint = strategyCenterVoApi:getCostSkillPoint(2)

            local colorTb = {nil, G_ColorRed, nil}
    		if costSkillPoint >= data.value then
    			flag = true
                colorTb = {}
    		end

            local desStr = getlocal("strategyCenter_newSkillUpgradeCostTips3", {costSkillPoint, data.value})
            local lb, height = G_getRichTextLabel(desStr, colorTb, descFontSize, cellSize.width * 0.7, 
                                        kCCTextAlignmentLeft, kCCVerticalTextAlignmentTop, 2, false)
            lb:setAnchorPoint(ccp(0, 1))
            lb:setPosition(10, cellSize.height * 0.5 + height * 0.5)
            cell:addChild(lb)
    	end
    	if flag == false then
    		isCanUpgrade = false
    	end
    	local stateSp = CCSprite:createWithSpriteFrameName(flag and "newUI_checkFlag_2.png" or "newUI_deldel.png")
    	stateSp:setAnchorPoint(ccp(1, 0.5))
    	stateSp:setPosition(ccp(cellSize.width - 10, cellSize.height / 2))
    	cell:addChild(stateSp)
    	if idx + 1 < cellNum then
    		local lineSp = LuaCCScale9Sprite:createWithSpriteFrameName("modifiersLine2.png", CCRect(2, 0, 1, 2), function()end)
    		lineSp:setContentSize(CCSizeMake(cellSize.width, lineSp:getContentSize().height))
    		lineSp:setPosition(ccp(cellSize.width / 2, 0))
    		cell:addChild(lineSp)
    	end
    end)
    conditionTv:setTableViewTouchPriority( - (self.layerNum - 1) * 20 - 3)
    conditionTv:setPosition(ccp((conditionBg:getContentSize().width - conditionTvSize.width) / 2, 15))
    conditionBg:addChild(conditionTv)

    local showMaxLevelUI
    self.upgradeBtn, self.upgradeMenu = nil,nil
    local function upgradeHandler()
    	G_showTipsDialog(getlocal("decorateUpSucess"))
    	skillLevel = strategyCenterVoApi:getSkillLevel(skillId)
    	nameStr = getlocal(skillCfgData.skillName) .. " " .. getlocal("fightLevel", {skillLevel})
    	nameLabel:setString(nameStr)
    	conditionTb = strategyCenterVoApi:getSkillUpgradeCondition(skillId, skillLevel)
    	if conditionTb == 0 then
    		showMaxLevelUI()
    	else
    		conditionTbSize = SizeOfTable((conditionTb == 0) and {} or conditionTb)
        	isCanUpgrade = true
        	conditionTv:reloadData()
            refreshSkillDesc()
        end
    	if type(upgradeCallback) == "function" then
    		upgradeCallback()
    	end
    	if self.upgradeBtn and tolua.cast(self.upgradeBtn, "CCMenuItem") and self.batchUpgradeBtn and tolua.cast(self.batchUpgradeBtn, "CCMenuItem") then
			self.upgradeBtn:setEnabled(isCanUpgrade)
			self.batchUpgradeBtn:setEnabled(isCanUpgrade)
		end
    end

	local upgradeBtnScale, priority, btnPosY = 1, -(self.layerNum - 1) * 20 - 4, conditionBg:getPositionY() - conditionBg:getContentSize().height - 50

	--升级
	self.upgradeBtn, self.upgradeMenu = G_createBotton(self.bgLayer, ccp(self.bgSize.width * 0.5 - 120, btnPosY), {getlocal("upgradeBuild"), G_getLS(22, 18)}, "newUI_btn5.png", "newUI_btn5.png", "newUI_btn5.png", function ( ... )
		
		strategyCenterVoApi:requestSkillUpgrade(function()

        	upgradeHandler()

        end, skillCfgData.tabType, skillId)

	end, upgradeBtnScale, priority, 5)

	--批量升级
	self.batchUpgradeBtn, self.batchUpgradeMenu = G_createBotton(self.bgLayer, ccp(self.bgSize.width * 0.5 + 120, btnPosY), {getlocal("ltzdz_batch_upgrade"), G_getLS(22, 18)}, "newUI_btn4.png", "newUI_btn4.png", "newUI_btn4.png", function ( ... )
		
		strategyCenterVoApi:showSkillBatchUpgradeSmallDialog(skillId, skillCfgData.tabType, function ( upgradeLv )
			strategyCenterVoApi:requestSkillUpgrade(function()

	        	upgradeHandler()
	        	
	        end, skillCfgData.tabType, skillId, upgradeLv)
		end, self.layerNum + 1)

	end, upgradeBtnScale, priority, 5)

	if self.upgradeBtn and self.batchUpgradeBtn then
		self.upgradeBtn:setEnabled(isCanUpgrade)
		self.batchUpgradeBtn:setEnabled(isCanUpgrade)
	end

	showMaxLevelUI = function()
    	self.bgSize.height = self.bgSize.height - conditionBg:getPositionY() + 25
    	if self.upgradeMenu and tolua.cast(self.upgradeMenu, "CCMenu") and self.batchUpgradeMenu and tolua.cast(self.batchUpgradeMenu, "CCMenu") then
    		self.upgradeMenu:removeFromParentAndCleanup(true)
	    	self.batchUpgradeMenu:removeFromParentAndCleanup(true)
    	end
    	self.upgradeBtn, self.upgradeMenu = nil, nil
    	self.batchUpgradeBtn, self.batchUpgradeMenu = nil, nil
    	conditionBg:removeFromParentAndCleanup(true)
    	self.bgLayer:setContentSize(self.bgSize)
        
    	titleBg:setPosition(ccp(self.bgSize.width * 0.5, self.bgSize.height - 23))
    	closeBtn:setPosition(ccp(self.bgSize.width-closeBtnItem:getContentSize().width-12,self.bgSize.height-closeBtnItem:getContentSize().height-10))
    	nameBg:setPosition(ccp(5, self.bgSize.height - 95))
    	skillIcon:setPosition(ccp(nameBg:getPositionX() + 5, nameBg:getPositionY() - 15))

        refreshSkillDesc()
	end
	if conditionTb == 0 then
		showMaxLevelUI()
    else
        refreshSkillDesc()
	end
end

-- 巅峰升级
function strategyCenterSmallDialog:showPeakednessUpgrade(layerNum, titleStr, upgradeCallback)
	local sd = strategyCenterSmallDialog:new()
    sd:initPeakednessUpgrade(layerNum, titleStr, upgradeCallback)
    return sd
end

function strategyCenterSmallDialog:initPeakednessUpgrade(layerNum, titleStr, upgradeCallback)
	self.layerNum = layerNum
    self.isUseAmi = true

    self.dialogLayer = CCLayer:create()
    
    -- 非面板区域的阴影
    local touchDialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png", CCRect(10, 10, 1, 1), function()end)
    touchDialogBg:setTouchPriority( - (layerNum - 1) * 20 - 1)
    touchDialogBg:setContentSize(CCSizeMake(G_VisibleSizeWidth, G_VisibleSizeHeight))
    touchDialogBg:setAnchorPoint(ccp(0.5, 0.5))
    touchDialogBg:setPosition(ccp(G_VisibleSizeWidth / 2, G_VisibleSizeHeight / 2))
    self.dialogLayer:addChild(touchDialogBg)

    local function closeDialog()
    	self:close()
    end
    self.bgSize = CCSizeMake(536,707)
    local function onClickClose()
        if G_checkClickEnable() == false then
            do return end
        else
            base.setWaitTime = G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)
        closeDialog()
    end
    local dialogBg, titleBg, titleLb, closeBtnItem, closeBtn = G_getNewDialogBg(self.bgSize, titleStr, 28, nil, self.layerNum, true, onClickClose, nil)
    self.bgLayer = dialogBg
    self.bgLayer:setContentSize(self.bgSize)
    self.bgLayer:setAnchorPoint(ccp(0.5, 0.5))
    self.bgLayer:setIsSallow(true)
    self.bgLayer:setPosition(ccp(G_VisibleSizeWidth / 2, G_VisibleSizeHeight / 2))
    self.dialogLayer:addChild(self.bgLayer, 2)

    self:show()
    sceneGame:addChild(self.dialogLayer, self.layerNum)

    --资源道具
    local id = "p5323"
    local cost = strategyCenterVoApi:getStrategyCenterCfg().strategy2.dfLvProp
    local itemData =  FormatItem(cost)[1]
    local propNum = bagVoApi:getItemNumId(tonumber(RemoveFirstChar(itemData.key)))
    local propName = getlocal("sample_prop_name_" .. RemoveFirstChar(id)) 
    -- print("propNum===> " .. propNum)

    local needPropTb = {} --需要的道具数
    local contentBg = LuaCCScale9Sprite:createWithSpriteFrameName("newUI_bkg6.png", CCRect(15, 15, 2, 2), function()end)
    contentBg:setContentSize(CCSizeMake(self.bgSize.width - 40, self.bgSize.height - 180))
    contentBg:setAnchorPoint(ccp(0.5, 1))
    contentBg:setPosition(ccp(self.bgSize.width / 2, self.bgSize.height - 60))
    self.bgLayer:addChild(contentBg)
    local tempTitleLb = GetTTFLabel(getlocal("plane_skill_condition_text"), G_isAsia() == false and 22 or 24, true)
	local conditionTitleBg, conditionTitleLb, conditionTitleLbHeight = G_createNewTitle({getlocal("plane_skill_condition_text"), G_isAsia() == false and 22 or 24, ccc3(254,194,54)}, CCSizeMake(tempTitleLb:getContentSize().width + (G_isAsia() == false and 130 or 100), 0), nil, true, "Helvetica-bold")
    conditionTitleBg:setAnchorPoint(ccp(0.5, 0))
    conditionTitleBg:setPosition(contentBg:getContentSize().width / 2, contentBg:getContentSize().height - G_getH(conditionTitleBg))
    contentBg:addChild(conditionTitleBg)
    local scLevel = strategyCenterVoApi:getLevel(2)
    local costTb = strategyCenterVoApi:getPeakednessUpgardeCost(scLevel)
    local costTbSize = SizeOfTable(costTb)
    local isCanUpgrade = (costTbSize > 0)
    local conditionTvSize = CCSizeMake(contentBg:getContentSize().width - 20, contentBg:getContentSize().height - conditionTitleLbHeight - 20)
    local conditionTv = G_createTableView(conditionTvSize, costTbSize, CCSizeMake(conditionTvSize.width, 65), function(cell, cellSize, idx, cellNum)
    	local data = costTb[idx + 1]
    	if data == nil then
    		do return end
    	end

        local resKey = data.key
        local costResNum = data.value
    	local resIcon = CCSprite:createWithSpriteFrameName(G_getResourceIcon(data.key))
    	resIcon:setAnchorPoint(ccp(0, 0.5))
    	resIcon:setPosition(ccp(10, cellSize.height / 2))
    	cell:addChild(resIcon)
    	local ownResNum = playerVoApi:getResByrkey(data.key)
		local ownResLb = GetTTFLabel(FormatNumber(ownResNum), 18)
		local costResLb = GetTTFLabel("/" .. FormatNumber(costResNum), 18)
		ownResLb:setAnchorPoint(ccp(0, 0.5))
		ownResLb:setPosition(ccp(resIcon:getPositionX() + resIcon:getContentSize().width, resIcon:getPositionY()))
		cell:addChild(ownResLb)
		costResLb:setAnchorPoint(ccp(0, 0.5))
		costResLb:setPosition(ccp(ownResLb:getPositionX() + ownResLb:getContentSize().width, resIcon:getPositionY()))
		cell:addChild(costResLb)


        -- local zyfsVoApi = G_getVoApi("zyfs") 
        -- local realNeed = zyfsVoApi:haveEffect(2, resKey, costResNum)
        -- if realNeed then
        --     --加上斜线
        --     local line = G_addSp(costResLb, ccp(G_getW(costResLb) * 0.5, G_getH(costResLb) * 0.5), "zyfs_line.png", {anchorCcp = ccp(0.5, 0.5)})
        --     line:setScale( 40 / G_getW(line) )
        --     line:setRotation(40)

        --     local realLb = GetTTFLabel(FormatNumber(realNeed), 18)
        --     realLb:setAnchorPoint(ccp(0, 0.5))
        --     costResLb:addChild(realLb)
        --     realLb:setPosition(G_getW(costResLb) + 15, G_getH(costResLb) * 0.5)
        --     realLb:setColor(costResLb:getColor())

        --     costResNum = realNeed
        -- end

		local stateSp
		if ownResNum < costResNum then
			isCanUpgrade = false
			ownResLb:setColor(G_ColorRed)
			stateSp = CCSprite:createWithSpriteFrameName("newUI_deldel.png")
            needPropTb[data.key] = true
		else
			stateSp = CCSprite:createWithSpriteFrameName("newUI_checkFlag_2.png")
		end
    	stateSp:setAnchorPoint(ccp(1, 0.5))
    	stateSp:setPosition(ccp(cellSize.width - 10, cellSize.height / 2))
    	cell:addChild(stateSp)
    	if idx + 1 < cellNum then
    		local lineSp = LuaCCScale9Sprite:createWithSpriteFrameName("sc_cutline.png", CCRect(2, 0, 1, 2), function()end)
    		lineSp:setContentSize(CCSizeMake(cellSize.width, lineSp:getContentSize().height))
    		lineSp:setPosition(ccp(cellSize.width / 2, 0))
    		cell:addChild(lineSp)
    	end
    end)
    conditionTv:setTableViewTouchPriority( - (self.layerNum - 1) * 20 - 3)
    conditionTv:setPosition(ccp((contentBg:getContentSize().width - conditionTvSize.width) / 2, 5))
    contentBg:addChild(conditionTv)

    local function onClickUpgrade(tag, obj)
		if G_checkClickEnable() == false then
            do return end
        else
            base.setWaitTime = G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)

        local needNum = SizeOfTable(needPropTb)
        local useResFunc = function ( uType )
            if uType and uType == 1 then
                --消耗道具
                bagVoApi:useItemNumId(tonumber(RemoveFirstChar(id)), needNum)
                --消耗资源
                for k, v in ipairs(costTb) do
                    if not needPropTb[v.key] then
                        playerVoApi:useResNum(v.key, v.value)
                    end
                end
            else
                for k, v in ipairs(costTb) do
                    playerVoApi:useResNum(v.key, v.value)
                end
            end
        end

        local realUpFunc = function ( uType )
            strategyCenterVoApi:requestPeakednessUpgrade(function()
                G_showTipsDialog(getlocal("decorateUpSucess"))
                useResFunc(uType)
                -- self:refreshPropShow()
                closeDialog()
                if type(upgradeCallback) == "function" then
                    upgradeCallback()
                end
            end)
        end

        if isCanUpgrade then
            realUpFunc() --资源升级
        else --使用道具升级
            local tipLb = getlocal("strategyCenter_levelup_tips", { needNum, propNum, itemData.name})
            local sureCallBack = function( ... )
                realUpFunc(1)
            end
            local cancleCallBack = function( ... )
        
            end
            local strInfo = {}
                    strInfo.desStr = tipLb
                    strInfo.propId = id

            smallDialog:showSureAndCancle("PanelHeaderPopup.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),sureCallBack,getlocal("dialog_title_prompt"),tipLb,nil,self.layerNum + 1)

            -- strategyCenterVoApi:showSureAndCancle("PanelHeaderPopup.png", CCSizeMake(550, 400), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10),
            --     sureCallBack, getlocal("dialog_title_prompt"), strInfo, 
            --     nil, 80, nil, nil, cancleCallBack)
        end
	end
	local upgradeBtnScale = 1
	local upgradeBtn = GetButtonItem("newUI_btn4.png", "newUI_btn4.png", "newUI_btn4.png", onClickUpgrade, 11, getlocal("upgradeBuild"), 24 / upgradeBtnScale)
	upgradeBtn:setScale(upgradeBtnScale)
	upgradeBtn:setAnchorPoint(ccp(0.5, 0.5))
	upgradeBtn:setPosition(self.bgSize.width / 2,60)
	local upgradeMenu = CCMenu:createWithItem(upgradeBtn)
	upgradeMenu:setPosition(ccp(0, 0))
	upgradeMenu:setTouchPriority( - (self.layerNum - 1) * 20 - 4)
	self.bgLayer:addChild(upgradeMenu)
	
    if propNum >= SizeOfTable(needPropTb) then --可以使用道具
         upgradeBtn:setEnabled(true)
    else
        upgradeBtn:setEnabled(isCanUpgrade)
    end
    self.upgradeBtn = upgradeBtn

    -- self:refreshPropShow()
end

function strategyCenterSmallDialog:refreshPropShow()
    if G_isNull(self.propIcon) == true then
        return
    end
    if self.propIcon then self.propIcon:removeFromParentAndCleanup(true) end
    self.propIcon = nil

    local id = "p5323"
    local cost= strategyCenterVoApi:getStrategyCenterCfg().strategy2.dfLvProp
    local info = FormatItem(cost)[1]
    local propNum = bagVoApi:getItemNumId(tonumber(RemoveFirstChar(info.key)))
    local numLb=GetTTFLabel("x"..FormatNumber(info.num),19)
    --加个图标
    -- local cost={p={{p5323=propNum,index=1}}}
   
    if G_isNull(self.upgradeBtn) == true then
        return
    end
    local px = G_getPx(self.upgradeBtn) + G_getW(self.upgradeBtn) * .5 + 10
    local py = G_getPy(self.upgradeBtn) -- - G_getH(self.upgradeBtn, true) * 0.5 

    local icon,iconScale=G_getItemIcon(info,100,true,self.layerNum,function() end)
    icon:setTouchPriority(-(self.layerNum-1)*20-4)
    icon:setAnchorPoint(ccp(0, 0.5))
    icon:setPosition(px, py)
    icon:setScale(0.5)
    icon:setVisible(false)
    
    numLb:setAnchorPoint(ccp(1,0))
    numLb:setPosition( G_getW(icon) - 3, 3)
    numLb:setScale(2)
    self.bgLayer:addChild(icon)
    icon:addChild(numLb, 1)
    self.propIcon = icon

    -- G_addScale9Sp(icon, ccp(G_getW(icon) - 20, 3), "newBlackFadeBar.png", CCRect(0, 0, 1, 9), 
    --         CCSizeMake(numLb:getContentSize().width + 15, numLb:getContentSize().height + 15),
    --          {rotate = 180,  anchorCcp = ccp(0, 1)})

end


function strategyCenterSmallDialog:showSureAndCancle(bgSrc,size,fullRect,inRect,callBack,title,content,isuseami,layerNum,align,align2,cancleCallBack)
      local sd=strategyCenterSmallDialog:new()
      sd:initSureAndCancle(bgSrc,size,fullRect,inRect,callBack,title,content,isuseami,layerNum,align,align2,cancleCallBack)
      return sd
end
function strategyCenterSmallDialog:initSureAndCancle(bgSrc,size,fullRect,inRect,callBack,title,content,isuseami,layerNum,align,align2,cancleCallBack)
    self.isTouch=istouch
    self.isUseAmi=isuseami

    local showBottomH = 100 -- 下边按钮高度100
    local showContentH = size.height - showBottomH

    local function touchHandler()

    end
    local dialogBg
    if isShowClose==true then
        local function close()
            self:close()
        end
        -- 66高度
        dialogBg = G_getNewDialogBg(size, title, 40, nil, layerNum, true, close)
        showContentH = showContentH - 66
    else
        dialogBg = G_getNewDialogBg2(size, layerNum, touchHandler)
        showContentH = showContentH - 50

        -- 标题
        local titleTb={title,30, G_ColorWhite}
        local titleLbSize=CCSizeMake(300,0)
        local titleBg,titleL,subHeight=G_createNewTitle(titleTb,titleLbSize,nil,true)
        titleBg:setPosition(ccp(size.width/2,size.height-50))
        dialogBg:addChild(titleBg)

        local dialogBg2 = LuaCCScale9Sprite:createWithSpriteFrameName("rewardPanelBg2.png",CCRect(20, 20, 1, 1),function ()end)
        dialogBg2:setContentSize(CCSizeMake(size.width-40,size.height-150))
        dialogBg2:setAnchorPoint(ccp(0.5,1))
        dialogBg2:setPosition(size.width/2,size.height-50)
        dialogBg:addChild(dialogBg2)
    end

    self.dialogLayer=CCLayer:create()
    self.dialogLayer:addChild(dialogBg,2)
    self.dialogLayer:setTouchPriority(-(layerNum-1)*20-1)
    self.dialogLayer:setBSwallowsTouches(true)

    self.bgSize=size
    self.bgLayer=dialogBg
    self.bgLayer:setContentSize(size)
    self.bgLayer:setPosition(getCenterPoint(self.dialogLayer))

    self:show()
    self:userHandler()

    local btnOk1,btnOk2,btnCancle1,btnCancle2,btnLbSize = "newUI_btn3.png","newUI_btn3.png","newUI_btn3.png","newUI_btn3.png",25
    local realalign,realValign=kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter
    if align~=nil then
        realalign=align
    end

    local realalign2=kCCTextAlignmentLeft
    if align2~=nil then
        realalign2=align2
    end

    local contentLb
    if isRichLabel and isRichLabel == "acTechUp" then
        local color1 = { nil, G_ColorGreen, nil,G_ColorYellow,nil }
        contentLb=G_addRichLabel(dialogBg, ccp(size.width/2, showBottomH+showContentH/2+10), getlocal("acTechUp_lb22",{content[1]}), {anchorCcp=ccp(0.5,0.5), color = color1, fw = size.width-60, ft = 22, kAlignment = kCCTextAlignmentLeft})
        -- contentLb=GetTTFLabelWrap(content,25,CCSize(size.width-60,0),realalign,realValign)Gy
        contentLb:setTag(518)
        local color2 = { nil, G_ColorYellow, nil}
        G_addRichLabel(dialogBg, ccp(size.width/2, showBottomH+showContentH/2+60), getlocal("acTechUp_lb23",{content[2]}), {anchorCcp=ccp(0.5,0.5), color = color2, fw = size.width-60, ft = 25, kAlignment = kCCTextAlignmentCenter})
        -- dialogBg:addChild(contentLb)
    else
        contentLb=GetTTFLabel(content.desStr, 22)
        contentLb:setAnchorPoint(ccp(0.5,0.5))
        contentLb:setPosition(ccp(size.width/2, showBottomH+showContentH/2))
        contentLb:setTag(518)
        dialogBg:addChild(contentLb)

        if content.propId then
            local propNum = bagVoApi:getItemNumId(tonumber(RemoveFirstChar(content.propId)))
            local numLb=GetTTFLabel("x"..FormatNumber(propNum),19)
            --加个图标
            local cost={}
            cost.p={{index=1}}
            cost.p[1][content.propId] = propNum
            local info = FormatItem(cost)[1]

            local px = G_getPx(contentLb) + G_getW(contentLb) * 0.5
            local py = G_getPy(contentLb)

            local icon,iconScale=G_getItemIcon(info,100,true,layerNum,function() end)
            icon:setTouchPriority(-(layerNum-1)*20-4)
            icon:setAnchorPoint(ccp(0, 0.5))
            icon:setPosition(px, py)
            icon:setScale(0.5)
            
            numLb:setAnchorPoint(ccp(1,0))
            numLb:setPosition( G_getW(icon) - 3, 3)
            numLb:setScale(2)
            self.bgLayer:addChild(icon)
            icon:addChild(numLb, 1)

            G_addScale9Sp(icon, ccp(G_getW(icon) - 20, 3), "newBlackFadeBar.png", CCRect(0, 0, 1, 9), 
                    CCSizeMake(numLb:getContentSize().width + 15, numLb:getContentSize().height + 15),
                     {rotate = 180,  anchorCcp = ccp(0, 1)})
        end
    end

    local alterBtnScale = 0.7
    --取消
    local function cancleHandler()
        PlayEffect(audioCfg.mouseClick)
        if cancleCallBack~=nil then
            cancleCallBack()
        end
        self:close()
    end
    local cancleItem
    if rightBtnStr and rightBtnStr~="" then
        cancleItem=GetButtonItem(btnOk1, btnOk2, btnOk2, cancleHandler, 2, rightBtnStr, btnLbSize/alterBtnScale)
    else
        cancleItem=GetButtonItem(btnCancle1, btnCancle2, btnCancle2, cancleHandler, 2, getlocal("cancel"), btnLbSize/alterBtnScale)
    end
    cancleItem:setScale(alterBtnScale)
    local cancleMenu=CCMenu:createWithItem(cancleItem);
    cancleMenu:setPosition(ccp(size.width-120,60))
    cancleMenu:setTouchPriority(-(layerNum-1)*20-2);
    dialogBg:addChild(cancleMenu)
    local leftPic1 = btnOk1
    local leftPic2 = btnOk2
    --确定
    local function sureHandler()
        PlayEffect(audioCfg.mouseClick)
        callBack()
        self:close()
    end
    local leftStr=getlocal("ok")
    local leftSize = btnLbSize

    local sureItem=GetButtonItem(leftPic1, leftPic2, leftPic2, sureHandler, 2, leftStr, leftSize/alterBtnScale)
    sureItem:setScale(alterBtnScale)
    local sureMenu=CCMenu:createWithItem(sureItem);
    sureMenu:setPosition(ccp(120,60))
    sureMenu:setTouchPriority(-(layerNum-1)*20-2);
    dialogBg:addChild(sureMenu)

    if isLeftInMiddle ==true then
        sureMenu:setPosition(ccp(dialogBg:getContentSize().width*0.5,60))
        cancleMenu:setVisible(false)
    end


    local function touchLuaSpr()

    end
    local touchDialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10, 10, 1, 1),touchLuaSpr)
    touchDialogBg:setTouchPriority(-(layerNum-1)*20-1)
    local rect=CCSizeMake(640,G_VisibleSizeHeight)
    touchDialogBg:setContentSize(rect)
    touchDialogBg:setOpacity(180)
    touchDialogBg:setPosition(getCenterPoint(self.dialogLayer))
    self.dialogLayer:addChild(touchDialogBg,1)

    sceneGame:addChild(self.dialogLayer,layerNum)
    self.dialogLayer:setPosition(ccp(0,0))
end

function strategyCenterSmallDialog:showSkillBatchUpgradeSmallDialog(sid, stype, callback, layerNum)
	local sd = strategyCenterSmallDialog:new()
    sd:initSkillBatchUpgradeSmallDialog(sid, stype, callback, layerNum)
    return sd
end

function strategyCenterSmallDialog:initSkillBatchUpgradeSmallDialog(sid, stype, callback, layerNum)
	self.layerNum = layerNum
    self.isUseAmi = true

    -- spriteController:addPlist("public/signIn.plist")
    -- spriteController:addTexture("public/signIn.png")

    local function closeDialog()
	    -- spriteController:removePlist("public/signIn.plist")
    	-- spriteController:removeTexture("public/signIn.png")
    	self:close()
    end

    self.dialogLayer = CCLayer:create()
    
    self.bgSize = CCSizeMake(570,460)

    local contentPosY = 0

    local contentLayer = CCNode:create()
    contentLayer:setContentSize(CCSizeMake(self.bgSize.width, 0))
    contentLayer:setAnchorPoint(Anchor.MiddleCenter)
    contentLayer:setPosition(ccp(self.bgSize.width * 0.5, 0))
    
    contentPosY = contentPosY - 65

    local skillIconSize = 80
    local leftOffsetWidth = 50
    local nameFontWidth = self.bgSize.width - 2 * leftOffsetWidth - skillIconSize - 20
    local nameFontSize = G_getLS(24, 22)
    local titleFontSize = G_getLS(22, 20)
    local fontSize = G_getLS(20, 18)
    local textOffsetY = 10

    local strategyCfg = strategyCenterVoApi:getStrategyCenterCfg()[string.format("strategy%d", stype)]

    local cfg = strategyCenterVoApi:getSkillCfgData(sid)
    local sLv = strategyCenterVoApi:getSkillLevel(sid)
    local maxLv = strategyCenterVoApi:getSkillLevelCanUpgrade(sid, stype)
    
    local skillIconSp = G_addSp(contentLayer, ccp(leftOffsetWidth + skillIconSize * 0.5, contentPosY - skillIconSize * 0.5), cfg.icon, {anchorCcp = Anchor.MiddleCenter, priority = - (self.layerNum - 1) * 20 - 3})
    skillIconSp:setScale(skillIconSize / G_getW(skillIconSp))

    local nameLb = G_addWrapLb(contentLayer, ccp(0, 0), getlocal(cfg.skillName), nameFontSize, nameFontWidth, {anchorCcp = Anchor.MiddleLeft})
    G_setP(nameLb, ccp(G_getPx(skillIconSp) + skillIconSize * 0.5 + 15, G_getPy(skillIconSp) + skillIconSize * 0.5 - G_getH(nameLb) * 0.5))

    --当前等级
    local curLvLb = G_addLb(contentLayer, ccp(0, 0), getlocal("fightLevel", {sLv}), titleFontSize, {anchorCcp = Anchor.MiddleLeft})
    G_setP(curLvLb, ccp(G_getPx(nameLb), G_getPy(nameLb) - G_getH(nameLb) * 0.5 - G_getH(curLvLb) * 0.5 - textOffsetY))
    --升级箭头
    local arrowSp = G_addSp(contentLayer, ccp(G_getPx(curLvLb) + G_getW(curLvLb) + 5, G_getPy(curLvLb)), "newUI_arrow3.png", {anchorCcp = Anchor.MiddleLeft})
    --等级变化
    local nextLvLb = G_addLb(contentLayer, ccp(G_getPx(arrowSp) + G_getW(arrowSp) + 5, G_getPy(curLvLb)), getlocal("fightLevel", {sLv}), titleFontSize, {anchorCcp = Anchor.MiddleLeft, fColor = G_ColorGreen})


    contentPosY = contentPosY - skillIconSize - 20

    local function createPointSp(parent, pos)
        local sp = G_addSp(parent, pos, "signInWordBg2.png" , {scale = 0.4, anchorCcp = ccp(0, 0.5), zorder = 2})
        G_addSp(sp, getCenterPoint(sp), "xlpd_corner.png" , {scale = 1.5, anchorCcp = ccp(0, 0.5)})
        G_addSp(sp, getCenterPoint(sp), "xlpd_corner.png" , {scale = -1.5, anchorCcp = ccp(0, 0.5)})
        return sp
    end

    local costContentHeight = 60
    local costContentLayer = CCNode:create()
    costContentLayer:setAnchorPoint(Anchor.MiddleCenter)
    costContentLayer:setContentSize(CCSizeMake(self.bgSize.width, 0))
    costContentLayer:setPosition(ccp(self.bgSize.width * 0.5, contentPosY))
    contentLayer:addChild(costContentLayer)

    local zorder = 2

    local titleTb = {getlocal("heroUpgradeCost"), titleFontSize, G_ColorWhite}
    local titleLbSize = CCSizeMake(300, 0)
    local titleBg, titleL, subHeight = G_createNewTitle(titleTb, titleLbSize, nil, true)
    titleBg:setPosition(ccp(self.bgSize.width * 0.5, G_getH(costContentLayer) - 32))
    costContentLayer:addChild(titleBg, zorder)

    local prePointSp1 = createPointSp(costContentLayer, ccp(50, G_getPy(titleBg) - 30))

    --升级消耗技能点
    local str = getlocal(string.format("strategyCenter_skillUpgradeCostPoint%d", stype))
    local SkillProp = strategyCenterVoApi:getStrategyCenterCfg().strategy1.jcSkillProp
    if stype == 2 then
        SkillProp = strategyCenterVoApi:getStrategyCenterCfg().strategy2.dfSkillProp
    end
	local cost = FormatItem(SkillProp,nil,true)[1]
	local skillPointLb = G_addItem(costContentLayer, self.layerNum + 1,ccp(G_getPx(prePointSp1) + G_getW(prePointSp1, true) + 10, G_getPy(prePointSp1)),50, cost, {isHideHasNum = true,anchorCcp = Anchor.MiddleLeft, touchNum=5})
	
    -- local skillPointLb = G_addWrapLb(costContentLayer, ccp(0, 0), str, fontSize, self.bgSize.width - 180, {anchorCcp = Anchor.MiddleLeft, zorder = zorder})
    -- G_setP(skillPointLb, ccp(G_getPx(prePointSp1) + G_getW(prePointSp1, true) + 10, G_getPy(prePointSp1)))

    -- local tmpLb = GetTTFLabel(str, fontSize)
    -- local realW = G_getW(tmpLb)
    -- if realW > G_getW(skillPointLb) then
    -- 	realW = G_getW(skillPointLb)
    -- end
    local realW = 60
    local ownPoint = strategyCenterVoApi:getSkillPoint(stype)
	local pointCostLb = G_addLb(costContentLayer, ccp(G_getPx(skillPointLb) + realW, G_getPy(skillPointLb)), "0", fontSize, {anchorCcp = Anchor.MiddleLeft, fColor = G_ColorGreen, zorder = zorder})
	local ownPointLb = G_addLb(costContentLayer, ccp(G_getPx(pointCostLb) + G_getW(pointCostLb), G_getPy(skillPointLb)), string.format("/%d", ownPoint), fontSize, {anchorCcp = Anchor.MiddleLeft, zorder = zorder})

	self.curLvLb, self.nextLvLb = curLvLb, nextLvLb
	self.pointCostLb, self.ownPointLb = pointCostLb, ownPointLb

	costContentHeight = costContentHeight + G_getH(skillPointLb,true) + 10

	--升级消耗道具
	if cfg.needProp ~= 0 then
		local iconSize = 50
		local prePointSp2 = createPointSp(costContentLayer, ccp(50, G_getPy(pointCostLb) - G_getH(pointCostLb) * 0.5 - 20 - iconSize * 0.5))

		local prop = FormatItem({p = {[strategyCfg.needProp[1]] = strategyCfg.needProp[2]}})[1]
        local icon = G_getItemIcon2(prop, iconSize, true, self.layerNum + 1, function ( ... )
			-- body
		end, {anchorCcp = Anchor.MiddleLeft, isNumShow = false})

		icon:setPosition(ccp(G_getPx(prePointSp2) + G_getW(prePointSp2, true) + 10, G_getPy(prePointSp2)))
		costContentLayer:addChild(icon, zorder)

	    local ownPropNum = bagVoApi:getItemNumId(prop.id)
		local propCostLb = G_addLb(costContentLayer, ccp(G_getPx(icon) + G_getW(icon, true) + 10, G_getPy(icon)), "0", fontSize, {anchorCcp = Anchor.MiddleLeft, fColor = G_ColorGreen, zorder = zorder})
		local ownPropLb = G_addLb(costContentLayer, ccp(G_getPx(propCostLb) + G_getW(propCostLb), G_getPy(propCostLb)), string.format("/%d", ownPropNum), fontSize, {anchorCcp = Anchor.MiddleLeft, zorder = zorder})
		self.propCostLb, self.ownPropLb = propCostLb, ownPropLb

		costContentHeight = costContentHeight + G_getH(icon, true) + 10
	end

	local kuangSp = G_addScale9Sp(costContentLayer, ccp(self.bgSize.width * 0.5, G_getH(costContentLayer)), "newUI_bkg.png", CCRect(15, 15, 2, 2), CCSizeMake(self.bgSize.width - 60, costContentHeight), {childNum = -1,anchorCcp = Anchor.UpperCenter})
	contentPosY = contentPosY - G_getH(kuangSp) - 60
    -- kuangSp:setOpacity(0)
	--提升等级
    str = getlocal("strategyCenter_skillUpgradeLv")
    local upgradeLvTipLb = G_addWrapLb(contentLayer, ccp(0, 60), str, fontSize, self.bgSize.width - 200, {anchorCcp = Anchor.MiddleLeft})

    local tmpLb = GetTTFLabel(str, fontSize)
    local upgradeLvTipLbWidth = G_getW(tmpLb)
    if upgradeLvTipLbWidth > G_getW(upgradeLvTipLb) then
    	upgradeLvTipLbWidth = G_getW(upgradeLvTipLb)
    end
    self.upgradeLvTipLbWidth = upgradeLvTipLbWidth
    self.upgradeLvWidth = 0

	local upgradeLvLb = G_addLb(contentLayer, ccp(0, 0), "0", fontSize, {anchorCcp = Anchor.MiddleLeft, fColor = G_ColorGreen})
	local maxUpgradeLvLb = G_addLb(contentLayer, ccp(0, 0), string.format("/%d", maxLv), fontSize, {anchorCcp = Anchor.MiddleLeft})

	self.upgradeLvTipLb, self.upgradeLvLb, self.maxUpgradeLvLb = upgradeLvTipLb, upgradeLvLb, maxUpgradeLvLb

	self.costPointNum, self.costPropNum = 0, 0
	self.upgradeLv = 0

	local function refresh(count)
		self.nextLvLb:setString(getlocal("fightLevel", {sLv + count}))

		self.costPointNum, self.costPropNum = 0, 0
		if count >= 1 then
			for k = (sLv + 1), (sLv + count) do
				self.costPointNum = self.costPointNum + strategyCfg.skillCost[k][string.format("needPoint%d", stype)]
				if cfg.needProp ~= 0 then
					self.costPropNum = self.costPropNum + strategyCfg.skillCost[k][string.format("needPropNum%d", stype)]
				end
			end	
		end
		self.pointCostLb:setString(tostring(self.costPointNum))
		G_setP(self.ownPointLb, ccp(G_getPx(self.pointCostLb) + G_getW(self.pointCostLb), G_getPy(self.ownPointLb)))

		if self.ownPropLb and self.propCostLb then
			G_setP(self.ownPropLb, ccp(G_getPx(self.pointCostLb) + G_getW(self.pointCostLb), G_getPy(self.ownPropLb)))
			if self.propCostLb and self.ownPropLb then
				self.propCostLb:setString(tostring(self.costPropNum))
				G_setP(self.ownPropLb, ccp(G_getPx(self.propCostLb) + G_getW(self.propCostLb), G_getPy(self.ownPropLb)))
			end	
		end
		
		self.upgradeLvLb:setString(tostring(count))

		self.upgradeLvWidth = self.upgradeLvTipLbWidth + G_getW(self.upgradeLvLb) + G_getW(self.maxUpgradeLvLb)
		G_setP(self.upgradeLvTipLb, ccp((self.bgSize.width - self.upgradeLvWidth) * 0.5, G_getPy(self.upgradeLvTipLb)))
		G_setP(self.upgradeLvLb, ccp(G_getPx(self.upgradeLvTipLb) + self.upgradeLvTipLbWidth, G_getPy(self.upgradeLvTipLb)))
		G_setP(self.maxUpgradeLvLb, ccp(G_getPx(self.upgradeLvLb) + G_getW(self.upgradeLvLb), G_getPy(self.upgradeLvTipLb)))
    end
    
    local sliderBg = G_addScale9Sp(contentLayer, ccp(self.bgSize.width * 0.5, contentPosY), "newUI_proBkg4.png", CCRect(15, 15, 2, 2), CCSizeMake(348, 60), {anchorCcp = Anchor.MiddleCenter, opacity = 0})
    
    --兑换的物品
    local slider, ctrlslider = G_addSlider(sliderBg, ccp(0, G_getH(sliderBg) * 0.5), function (count)

    	self.upgradeLv = count
        refresh(self.upgradeLv)

    end, {anchorCcp = Anchor.MiddleLeft, minValue = 0, maxValue = maxLv, startValue = 0, priority = -(self.layerNum - 1) * 20 - 3, scale = 1})

    contentPosY = contentPosY - G_getH(sliderBg)

    self.upgradeLvTipLb:setPositionY(contentPosY)

    contentPosY = contentPosY - G_getH(self.upgradeLvTipLb) - 35

    refresh(0)

    local btnScale, priority = 1, -(self.layerNum - 1) * 20 - 3
    --升级
 	G_createBotton(contentLayer, ccp(self.bgSize.width * 0.5 + 130, contentPosY), {getlocal("upgradeBuild"), G_getLS(22, 18)}, "newUI_btn4.png", "newUI_btn4.png", "newUI_btn4.png", function ( ... )
 		if self.upgradeLv <= 0 then
 			G_showTipsDialog(getlocal("strategyCenter_skillUpgradeLvNull"))
 			do return end
 		end

 		if callback then
 			callback(self.upgradeLv)
 			closeDialog()
 		end

 	end, btnScale, priority)

 	--取消
 	G_createBotton(contentLayer, ccp(self.bgSize.width * 0.5 - 130, contentPosY), {getlocal("cancel"), G_getLS(22, 18)}, "newUI_btn5.png", "newUI_btn5.png", "newUI_btn5.png", function ( ... )

		closeDialog()

 	end, btnScale, priority)

 	contentPosY = contentPosY - 60

 	self.bgSize = CCSizeMake(self.bgSize.width, math.abs(contentPosY))

    self.bgLayer = G_getNewDialogBg2(self.bgSize, self.layerNum, function ( ... )
    	
    end)
    self.bgLayer:setContentSize(self.bgSize)
    self.bgLayer:setAnchorPoint(ccp(0.5, 0.5))
    self.bgLayer:setTouchPriority(-(self.layerNum - 1) * 20 - 2)
    self.bgLayer:setIsSallow(true)
    self.bgLayer:setPosition(ccp(G_SW * 0.5, G_SH * 0.5))
    -- self.bgLayer:setOpacity(0)
    self.dialogLayer:addChild(self.bgLayer, 2)

    local title = G_addWrapLb(self.bgLayer, ccp(G_getW(self.bgLayer) * .5, G_getH(self.bgLayer) - 10), getlocal("ltzdz_batch_upgrade"), fontSize, self.bgSize.width, {lbType = "center", anchorCcp = ccp(0.5,1)})

    -- local infoBg = G_addScale9Sp(self.bgLayer, getCenterPoint(self.bgLayer), "TankInforPanel.png",CCRect(130, 50, 1, 1), CCSizeMake(570,460), {childNum = 0,anchorCcp=ccp(0.5, 0.5)})

    contentLayer:setPosition(ccp(self.bgSize.width * 0.5, self.bgSize.height))
    self.bgLayer:addChild(contentLayer,1)

    self:show()

    
    G_addScale9Sp(self.dialogLayer, getCenterPoint(self.dialogLayer), "BlackBg.png", CCRect(2, 2, 2, 2), Screen.size, {anchorCcp = Anchor.MiddleCenter, callFun = function (...)
        
        closeDialog()
        
    end, opacity = 0.8 * 255, priority = -(self.layerNum - 1) * 20 - 1})

    sceneGame:addChild(self.dialogLayer, self.layerNum)
    self.dialogLayer:setPosition(ccp(0, 0))
    self.dialogLayer:setTouchPriority(-(self.layerNum - 1) * 20 - 1)
end

function strategyCenterSmallDialog:dispose()
	self = nil
end