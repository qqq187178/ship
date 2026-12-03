-- 装扮宝库 切换抽奖宝库弹板
acZbbkSwitchPoolSD=newSmallDialog:new()

function acZbbkSwitchPoolSD:new(selfPoolList, allPoolList, curSelectID)
	local nc={}
	setmetatable(nc,self)
	self.__index=self
    nc.selfPoolList = selfPoolList
    nc.allPoolList = allPoolList
    nc.curSelectID = curSelectID

	return nc
end

function acZbbkSwitchPoolSD:initContent()
    self.confirmCallFun = self.dataTb.confirmFun
    self.poolList = acZbbkVoApi:getTreasureCfg()
    self.verStr = ""
    local acVo = acZbbkVoApi:getAcVo()
    if acVo and acVo.appear > 1 then
        self.verStr = "_v"..acVo.appear
    end

    -- banner
    local function bannerTouch()
        if G_checkClickEnable()==false then
            do
                return
            end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)

        local poolCfg = self.poolList[1]

        local paramTb = {nil, nil, poolCfg.treasureID}
        local function sureFunc()
            if self.confirmCallFun then
                self.confirmCallFun(paramTb)
            end
            self:close()
        end

        -- 确认弹板
        acZbbkVoApi:showRewardPreSD(self.layerNum+1, poolCfg.treasureID, sureFunc, false)
    end
    local bannerSp = G_addSp_noPlist(self.bgLayer, "public/acZbbk/ac_zbbk_topBg"..self.verStr..".png", ccp(self.dialogWidth/2, self.dialogHeight-50), {anchorCcp=ccp(0.5, 1), childNum=1})
    -- banner上的一行文字
    local bannerTitleBg = G_addSp(bannerSp, ccp(G_getW(bannerSp), G_getH(bannerSp)), "ac_zbbk_txtBg3.png", {anchorCcp=ccp(1, 1), opacity=255, childNum=1})
    G_addLb(bannerTitleBg, ccp(G_getW(bannerTitleBg)-10, G_getH(bannerTitleBg)/2), getlocal("ac_zbbk_lbPoolTitle1"..self.verStr), G_getLS(20, 18), {anchorCcp=ccp(1, 0.5), childNum=1})

    -- tableview上的一行标题
    local tvTitleBg = G_addSp(self.bgLayer, ccp(self.dialogWidth/2, bannerSp:getPositionY()-G_getH(bannerSp)-5), "newUI_titleBkg1.png", {anchorCcp=ccp(0.5, 1), opacity=255, childNum=1})
    G_addLb(tvTitleBg, getCenterPoint(tvTitleBg), getlocal("ac_zbbk_lbPoolTitle2"), G_getLS(20, 18), {anchorCcp=ccp(0.5, 0.5), childNum=1})

    -- 探索按钮
    local btnScale = 0.9
    local searchBtn = G_addBtn(bannerSp, self.layerNum, ccp(G_getW(bannerSp)-15, 5), getlocal("activity_equipSearch_subTitle_1"), "newUI_btn5.png", "newUI_btn5.png", bannerTouch, {anchorCcp=ccp(1, 0), childNum=1, touchNum=8, ftag=11})
    searchBtn:setScale(0.9)
    local btnLb = searchBtn:getChildByTag(11)
    if btnLb and tolua.cast(btnLb,"CCLabelTTF") then
        btnLb:setScale(1/btnScale)
    end
    
    local tvY = 20
    local tvH = tvTitleBg:getPositionY()-G_getH(tvTitleBg)-5-tvY

    -- 奖励选择部分
	self.cellHeight = 180
    
    -- tableview
    local function callBack(...)
        return self:eventHandler1(...)
    end
    local hd1= LuaEventHandler:createHandler(callBack)
    self.tv1=LuaCCTableView:createWithEventHandler(hd1,CCSizeMake(self.dialogWidth, tvH),nil)
    self.tv1:setPosition(ccp(0, tvY))
    self.tv1:setMaxDisToBottomOrTop(80)
    self.tv1:setTableViewTouchPriority(-(self.layerNum-1)*20-6)
    self.bgLayer:addChild(self.tv1,1)

    
    -- 防止点穿
    local touchBlockTop=G_addScale9Sp(self.bgLayer, ccp(0, tvY+tvH), "BlackAlphaBg.png", CCRect(9, 9, 2, 2), CCSizeMake(self.dialogWidth, G_SH), {anchorCcp=ccp(0,0), childNum=1, layerNum=self.layerNum, opacity=0, touchNum=7})
    local touchBlockBottom=G_addScale9Sp(self.bgLayer, ccp(0, tvY), "BlackAlphaBg.png", CCRect(9, 9, 2, 2), CCSizeMake(self.dialogWidth, G_SH), {anchorCcp=ccp(0,1), childNum=1, layerNum=self.layerNum, opacity=0, touchNum=7})

end

function acZbbkSwitchPoolSD:eventHandler1(handler,fn,idx,cel)
    local eachLineNum = 2
    local idTb = acZbbkVoApi:checkRandomIdTb()
    if fn=="numberOfCellsInTableView" then
        return math.ceil(SizeOfTable(idTb)/eachLineNum)
    elseif fn=="tableCellSizeForIndex" then
        local tmpSize
        tmpSize = CCSizeMake(self.dialogWidth, self.cellHeight)
        return tmpSize
    elseif fn=="tableCellAtIndex" then
        local cell=CCTableViewCell:new()
        cell:autorelease()

        local bgW = 258
        local bgH = 175
        local bgInterval = 5
        local sx=G_getCenterSx(self.dialogWidth, bgW, eachLineNum, bgInterval)

        for i = 1, eachLineNum, 1 do
            local poolIndex = idx*eachLineNum+i
            local treasureId = idTb[poolIndex]
            local poolCfg = acZbbkVoApi:getTreasureCfg(treasureId)
            if poolCfg then
                local treasureType = poolCfg.treasureType
                local canDrawFlag, pInfo = self:getCanDrawFlag(treasureId) -- 触发宝库是否被触发了
                local paramTb = {}
                if treasureType == 1 then
                    paramTb={nil, nil, treasureId}
                else
                    paramTb = pInfo
                end

                -- 图标背景
                local function changeHandler()
                    if G_checkClickEnable()==false then
                        do
                            return
                        end
                    else
                        base.setWaitTime=G_getCurDeviceMillTime()
                    end
                    PlayEffect(audioCfg.mouseClick)

                    if treasureType ~= 1 and canDrawFlag == false then
                        G_showTipsDialog(getlocal("ac_zbbk_tipsNoFind"))
                        do return end
                    end

                    if self.curSelectID == poolCfg.treasureID then
                        -- G_showTipsDialog(getlocal("ac_zbbk_tipsNeedNotChange"))
                        -- do return end
                    end

                    local function sureFunc()
                        if self.confirmCallFun then
                            self.confirmCallFun(paramTb)
                        end
                        self:close()
                    end

                    -- 确认弹板
                    acZbbkVoApi:showRewardPreSD(self.layerNum+1, poolCfg.treasureID, sureFunc, false, pInfo)
                end
                local bgX = sx+(i-1) * (bgW + bgInterval)
                local spStr = "ac_zbbk_bgFind.png"
                if canDrawFlag == false then
                    spStr = "ac_zbbk_bgNoFind.png"
                end
                local changeSp = G_addSp(cell, ccp(bgX, self.cellHeight), spStr, {anchorCcp=ccp(0.5, 1), opacity=255, childNum=1, layerNum=self.layerNum, touchNum=5, callFun=changeHandler})

                -- 大奖奖励图标
                local iconW = 100
                local award = FormatItem(poolCfg.superR)[1]
                local movePosCfg = poolCfg.location or {0, 0}
                local icon = G_addSp(changeSp, ccp(bgW/2+movePosCfg[1], bgH/2+movePosCfg[2]), award.pic, {anchorCcp=ccp(0.5, 0.5), opacity=255, childNum=1, scale=1.3})
                
                if treasureType ~= 1 then -- 判断是否触发了
                    if poolCfg.numLimit > 0 then
                        local leftN = acZbbkVoApi:getTreasureLeftNum(poolCfg.treasureID)
                        local leftShow = leftN and leftN or poolCfg.numLimit -- 剩余宝库数量
                        G_addLb(changeSp, ccp(bgW/2, G_getH(changeSp)-5), getlocal("ac_xhlb_lb6", {leftShow}), G_getLS(16, 14), {anchorCcp=ccp(0.5, 1), childNum=2})
                    end
                    if canDrawFlag == false then
                        -- G_addScale9Sp(changeSp, getCenterPoint(changeSp), "BlackAlphaBg.png", CCRect(9, 9, 2, 2), CCSizeMake(G_getW(changeSp), G_getH(changeSp)), {anchorCcp=ccp(0.5, 0.5), childNum=3, layerNum=self.layerNum, opacity=185, touchNum=1})
                        icon:setColor(ccc3(128, 128, 128))
                    end
                end
            end
        end

        return cell
    elseif fn=="ccTouchBegan" then
        self.isMoved=false
        return true
    elseif fn=="ccTouchMoved" then
        self.isMoved=true
    elseif fn=="ccTouchEnded"  then

    end
end

-- 判断宝库被触发了没
function acZbbkSwitchPoolSD:getCanDrawFlag(treasureID)
    local canDrawFlag = false
    local poolInfo
    -- if self.selfPoolList then
    --     for k, v in pairs(self.selfPoolList) do
    --         if v[3] == treasureID then
    --             canDrawFlag = true
    --             poolInfo = v
    --             do break end
    --         end
    --     end
    -- end
    if poolInfo == nil then
        for k, v in pairs(self.allPoolList) do
            if v[3] == treasureID then
                canDrawFlag = true
                poolInfo = v
                do break end
            end
        end 
    end
    return canDrawFlag, poolInfo
end

function acZbbkSwitchPoolSD:updateUI()
    if G_checkCanRrefreshAfterRequest(self) == true then
        if self.tv1 and tolua.cast(self.tv1, "LuaCCTableView") then
            self.taskList = acZbbkVoApi:getAllTaskInfo()

            local recordPoint = self.tv1:getRecordPoint()
            self.tv1:reloadData()
            self.tv1:recoverToRecordPoint(recordPoint)
        end
    end
end

function acZbbkSwitchPoolSD:dispose()
    if self.confirmCallFun then
        self.confirmCallFun()
    end
    self.layerNum = nil
    if self.bgLayer and tolua.cast(self.bgLayer, "LuaCCScale9Sprite") then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer = nil
    end
    self = nil
end