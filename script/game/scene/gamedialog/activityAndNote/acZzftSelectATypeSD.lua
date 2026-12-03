-- 组装飞艇 选择飞艇类型的弹板
acZzftSelectATypeSD=newSmallDialog:new()

function acZzftSelectATypeSD:new()
	local nc={}
	setmetatable(nc,self)
	self.__index=self
    nc.selectType = 1
    nc.allTabs={}
    nc.tabUnselectFrame={}
    nc.tabSelectFrame = {}

	return nc
end

function acZzftSelectATypeSD:initContent()
    local confirmCallBack = self.dataTb.confirmFun
    local topDescLb = G_addWrapLb(self.bgLayer, ccp(self.dialogWidth/2, self.dialogHeight - 70), getlocal("ac_zzft_lb_canNotChange"), G_getLS(20,18), self.dialogWidth-20, {anchorCcp=ccp(0.5, 0.5),lbType="center", childNum=1, fColor=G_ColorRed})

    -- 两个箭头
    local arrowY = self.dialogHeight-177
    local arrowLeft = G_addSp(self.bgLayer, ccp(0, arrowY), "newUI_goto.png", {anchorCcp=ccp(0.5, 0.5), childNum=3})
    arrowLeft:setRotation(180)

    local arrowRight = G_addSp(self.bgLayer, ccp(self.dialogWidth, arrowY), "newUI_goto.png", {anchorCcp=ccp(0.5, 0.5), childNum=3})

    -- 类型
    self:initTypeTv()

    -- 描述
    local rewardBgSp=G_addScale9Sp(self.bgLayer, ccp(self.dialogWidth/2, 90), "newUI_bkg9.png", CCRect(14,14,1,1), CCSizeMake(self.dialogWidth-10, 275), {anchorCcp=ccp(0.5, 0), childNum=1} )
    local sp2=G_addSp(rewardBgSp, ccp(G_getW(rewardBgSp)*0.5,G_getH(rewardBgSp)), "newUI_titleBkg3.png", {anchorCcp=ccp(0.5,1)})
    G_addLb(sp2, G_getC(sp2), getlocal("super_weapon_challenge_reward_preview"), G_getLS(20,18), {anchorCcp=ccp(0.5,0.5)})

    -- 奖励
    self:initRTv()

    self:tabClick(1)

    -- 确定选择按钮
    local function btnFunc()
        if G_checkClickEnable()==false then
            do return end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)
        if self.selectType == nil then
            smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("ac_concharge_lab4"),28)
            do return end
        end

        local function confirmFun()
            if confirmCallBack then
                confirmCallBack(self.selectType)
            end
            self:close()
        end
        smallDialog:showSureAndCancle("PanelHeaderPopup.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),confirmFun,getlocal("dialog_title_prompt"),getlocal("ac_zzft_lb_tipsConfirm"),nil,self.layerNum+1)
    end
    local selectBtn = G_addBtn(self.bgLayer, self.layerNum, ccp(self.dialogWidth/2, 50), getlocal("ac_zzft_lb_btnSelect"), "newUI_btn4.png", "newUI_btn4.png", btnFunc, {anchorCcp=ccp(0.5, 0.5)})
end

function acZzftSelectATypeSD:initTypeTv()
    local rangeTb = acZzftVoApi:getAcCfg("select") -- 可以选择飞艇的范围
    local cellW = 175
    local cellH = 185
    local tv
    local function tvCallBack(handler,fn,idx,cel)
        if fn=="numberOfCellsInTableView" then
            return #rangeTb
        elseif fn=="tableCellSizeForIndex" then
            return  CCSizeMake(cellW, cellH)
        elseif fn=="tableCellAtIndex" then
            local cell=CCTableViewCell:new()
            cell:autorelease()

            local btnIndex = idx+1

            local function clickTabBtn(tag, object)
                if G_checkClickEnable() == false then
                    do return end
                else
                    base.setWaitTime = G_getCurDeviceMillTime()
                end
                PlayEffect(audioCfg.mouseClick)

                self:tabClick(tag)
            end
            
            local tabBI = GetButtonItem("airship_prop_a"..rangeTb[btnIndex]..".png","airship_prop_a"..rangeTb[btnIndex]..".png","airship_prop_a"..rangeTb[btnIndex]..".png",clickTabBtn,btnIndex,nil,nil,nil,nil,nil,nil,true)
            local tabBtn=CCMenu:createWithItem(tabBI)
            tabBtn:setAnchorPoint(ccp(0.5,0.5))
            tabBtn:setPosition(ccp(cellW/2, cellH/2))

            local scaleValue = 1.5
            tabBI:setScale(scaleValue)


            self.closeBtn:setTouchPriority(-(self.layerNum-1)*20-15)
            tabBtn:setTouchPriority(-(self.layerNum-1)*20-14)
            cell:addChild(tabBtn)
            table.insert(self.allTabs,tabBI)
            
            self.tabUnselectFrame[btnIndex] = G_addSp(tabBI, getCenterPoint(tabBI), "ac_zzft_unselect.png", {anchorCcp=ccp(0.5,0.5), childNum=-1, scale=1/scaleValue})
            self.tabSelectFrame[btnIndex] = G_addSp(tabBI, getCenterPoint(tabBI), "ac_zzft_selected.png", {anchorCcp=ccp(0.5,0.5), childNum=-1, scale=1/scaleValue})

            return cell
        elseif fn=="ccTouchBegan" then
            self.isMoved=false
            return true
        elseif fn=="ccTouchMoved" then
            self.isMoved=true
        elseif fn=="ccTouchEnded"  then
        end
    end
    local hd=LuaEventHandler:createHandler(tvCallBack)
    tv=LuaCCTableView:createHorizontalWithEventHandler(hd,CCSizeMake(self.dialogWidth,cellH),nil)
    tv:setAnchorPoint(ccp(0,1))
    tv:setTableViewTouchPriority(-(self.layerNum-1)*20-15)
    tv:setPosition(ccp(0, self.dialogHeight-265))
    tv:setMaxDisToBottomOrTop(120)
    self.bgLayer:addChild(tv,2)
end

-- 奖励的tv
function acZzftSelectATypeSD:initRTv()
    -- 商品信息
    self.propList = acZzftVoApi:getRTbByType(self.selectType)
    
    local tvY = 100
    local tvH = 220

    local function callBack(...)
        return self:eventHandler(...)
    end
    local hd = LuaEventHandler:createHandler(callBack)
    self.tvReward = LuaCCTableView:createWithEventHandler(hd, CCSizeMake(self.dialogWidth, tvH), nil)
    self.tvReward:setTableViewTouchPriority(-(self.layerNum - 1) * 20 - 5)
    self.tvReward:setAnchorPoint(ccp(0, 0))
    self.tvReward:setPosition(ccp(0, tvY))
    self.tvReward:setMaxDisToBottomOrTop(120)
    self.bgLayer:addChild(self.tvReward, 2)
end

function acZzftSelectATypeSD:eventHandler(handler,fn,idx,cel)
    local cellHeight = 110
    if fn=="numberOfCellsInTableView" then
        return math.ceil(SizeOfTable(self.propList)/4)
    elseif fn=="tableCellSizeForIndex" then
        return CCSizeMake(self.dialogWidth,cellHeight)
    elseif fn=="tableCellAtIndex" then
        local cell=CCTableViewCell:new()
        cell:autorelease()

        local function checkTvScroll()
            -- if self.tvReward and self.tvReward:getScrollEnable()==true and self.tvReward:getIsScrolled()==false then
            --     return true
            -- else
            --     return false
            -- end
        end

        local itemW = 100
        local itemInterval = 15
        local cellIndex = idx+1
        local shopNum=4

        local beginX = (self.dialogWidth - itemW * shopNum - itemInterval * (shopNum - 1))/2 + itemW/2
        for i = 1, shopNum, 1 do
            local propIndex = idx*shopNum+i
            local propInfo = self.propList[propIndex]
            if propInfo then
                
                -- 道具图标
                local icon, iconScale = G_getItemIcon(propInfo, itemW, true, self.layerNum, checkTvScroll)
                icon:setTouchPriority(-(self.layerNum - 1) * 20 - 3)
                icon:setAnchorPoint(ccp(0.5, 1))
                icon:setPosition(ccp(beginX, cellHeight))
                cell:addChild(icon, 1)
                if propInfo.type == "p" then
                    G_showPropDetail2(propInfo.key, icon, nil, nil, self.layerNum, nil, -326, nil, -(self.layerNum - 1) * 20 - 4)
                end

                beginX = beginX + (itemW + itemInterval)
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

function acZzftSelectATypeSD:tabClick(idx,isEffect)
    if isEffect==false then
    else
        PlayEffect(audioCfg.mouseClick)
    end
    local function callBack()
        for k,v in pairs(self.allTabs) do
            if k==idx then
                v:setEnabled(false)
                self.selectType=idx
                self:getDataByIdx(idx)
            else
                v:setEnabled(true)
            end
        end
    end
    callBack()
end

function acZzftSelectATypeSD:getDataByIdx(tabType)
    if tabType==nil then
        tabType=1
    end
    self:switchTab(tabType)
end

function acZzftSelectATypeSD:switchTab(tabType)
    if tabType==nil then
        tabType=1
    end

    -- 刷新奖励展示
    if self.tvReward and tolua.cast(self.tvReward, "LuaCCTableView") then
        self.propList = acZzftVoApi:getRTbByType(self.selectType)
        self.tvReward:reloadData()
    end

    for k, v in pairs(self.tabSelectFrame) do
        if k == tabType then
            v:setOpacity(255)
        else
            v:setOpacity(0)
        end
    end

    for k, v in pairs(self.tabUnselectFrame) do
        if k ~= tabType then
            v:setOpacity(255)
        else
            v:setOpacity(0)
        end
    end
end

function acZzftSelectATypeSD:dispose()
    self.layerNum = nil
    self.selectType = nil
    self.allTabs=nil
    self.tabUnselectFrame = nil
    self.tabSelectFrame = nil
    if self.bgLayer and tolua.cast(self.bgLayer, "LuaCCScale9Sprite") then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer = nil
    end
    self = nil
end