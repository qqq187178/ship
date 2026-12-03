newNearSearchDialog=newSmallDialog:new()

function newNearSearchDialog:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    G_ap("public/newNearSearchImage")
    G_ap("public/acYdcz/acYdczImage")
    CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("public/near_search_image.plist")
    mainUI:hideWorldSomeUI()

    return nc
end

function newNearSearchDialog:disposeOther() 
    if self.slider then
        self.tabCTb[self.tabIndex+1] = math.floor(self.slider:getValue())
    end
    nearSearchVoApi:setTabIdx(self.tabCTb)
    G_rp("public/newNearSearchImage")
    G_rp("public/acYdcz/acYdczImage")
    CCSpriteFrameCache:sharedSpriteFrameCache():removeSpriteFramesFromFile("public/near_search_image.plist")
    CCTextureCache:sharedTextureCache():removeTextureForKey("public/near_search_image.pvr.ccz")
    mainUI:showWorldSomeUI()
end

-- 获取当前军团贡献是否足够
function newNearSearchDialog:checkAllianceDonate(costNum)
    -- 玩家剩余军团贡献
    local donateCount=allianceMemberVoApi:getCanUseDonate(playerVoApi:getUid())
    -- 不足
    if donateCount<costNum then
        return false
    else
        return true
    end
end

function newNearSearchDialog:refreshTab()
    if self.rNode~=nil then
		self.rNode:removeFromParentAndCleanup(true)
		self.rNode=nil
	end
    self.slider = nil
    self.lbNum = nil
	self.rNode = CCNode:create()
    -- self.rNode:setPosition(G_getW(parent)/2, G_getH(parent)-450)
    self.bgLayer:addChild(self.rNode,2)
 
    local blackBg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10, 10, 1, 1),function()end)
    blackBg:setTouchPriority(- (self.layerNum - 1) * 20 - 1)
    blackBg:setContentSize(CCSizeMake(self.dialogWidth,self.dialogHeight))
    blackBg:setOpacity(250)
    blackBg:setAnchorPoint(ccp(0,0))
    blackBg:setPosition(ccp(0,0))
    self.rNode:addChild(blackBg,1)

    local bgWidth = self.dialogWidth
    local bgHeight = 165
    local bg1 = LuaCCScale9Sprite:createWithSpriteFrameName("nnsImage_bg1.png",CCRect(320, 90, 1, 1),function()end)
    bg1:setContentSize(CCSizeMake(bgWidth, bgHeight))
    bg1:setTouchPriority(- (self.layerNum - 1) * 20 - 2)
    self.rNode:addChild(bg1, 1)
    bg1:setAnchorPoint(ccp(0.5,1))
    bg1:setPosition(ccp(self.dialogWidth/2,self.dialogHeight))

    local titleStr = getlocal("newSearch_tab"..self.tabIndex)
    G_addLb(bg1, ccp(G_getW(bg1)/2,G_getH(bg1)-20), titleStr, G_getLS(22,18), {anchorCcp=ccp(0.5,0.5)})

    local bg2 = LuaCCSprite:createWithSpriteFrameName("nnsImage_bg2.png",function()end)
    bg2:setAnchorPoint(ccp(0.5,0))
    bg2:setPosition(ccp(self.dialogWidth/2,0))
    self.rNode:addChild(bg2,1)
    bg2:setTouchPriority(- (self.layerNum - 1) * 20 - 2)

    local selectMin,selectMax = 1,1

    if self.tabIndex >= 2 and self.tabIndex <= 6 then 
        selectMax = 50
    elseif self.tabIndex == 1 then
        selectMax = math.min(alienMonsterVoApi:getMonsterMapLevelMax(),alienMonsterVoApi:getCanAttackMonsterLevel())
    end

    local selectNum = 0
    local deductNumLb = nil -- 抵扣道具的数量
    local sliderPosY = G_getH(bg2) - 60

    local function sliderTouch(handler,object)
        if self.slider then
            selectNum = math.floor(self.slider:getValue())

            if self.lbNum then
                self.lbNum:setString(math.floor(self.slider:getValue()).."/"..selectMax)
            end
        end
    end
    local spBg = CCSprite:createWithSpriteFrameName("newUI_proBkg.png")
    local spPr = CCSprite:createWithSpriteFrameName("newUI_pro.png")
    local spPr1 = CCSprite:createWithSpriteFrameName("newUI_pro3.png")
    local slider = LuaCCControlSlider:create(spBg,spPr,spPr1,sliderTouch)
    slider:setTouchPriority(-(self.layerNum-1)*20-6)
    slider:setIsSallow(true)
    slider:setMinimumValue(selectMin)
    self.slider=slider

    slider:setMaximumValue(selectMax)
    slider:setAnchorPoint(ccp(0.5, 0.5))
    slider:setPosition(bgWidth/2, sliderPosY)
    slider:setTag(99)
    bg2:addChild(slider,2)

    local function resetSliderValue(valueNum)
        if valueNum and valueNum >= selectMin and valueNum <= selectMax then
            slider:setValue(valueNum)
        end
    end

    local function touchNumBg(object,name,tag)
        local numLen = string.len(selectMax)
        smallDialog:showSetNumDialog("aD_smallBg.png", CCSizeMake(550,400),CCRect(134, 100, 2, 1),true,self.layerNum+1,numLen,resetSliderValue,getlocal("yh_inputNum_title"),getlocal("newSearch_lb1"))
    end

    local numBg = LuaCCSprite:createWithSpriteFrameName("newUI_bkg14.png",touchNumBg)
    numBg:setAnchorPoint(ccp(0.5,0.5))
    numBg:setTouchPriority(-(self.layerNum-1)*20-7)
    numBg:setPosition(70,slider:getPositionY())
    bg2:addChild(numBg,3)

    self.lbNum=GetTTFLabel(math.floor(self.slider:getValue()).."/"..selectMax,18)
    self.lbNum:setPosition(numBg:getContentSize().width/2,numBg:getContentSize().height/2)
    self.lbNum:setAnchorPoint(ccp(0.5,0.5))
    numBg:addChild(self.lbNum,2)

    if self.tabCTb[self.tabIndex+1] ~= nil and tonumber(self.tabCTb[self.tabIndex+1]) ~= nil and tonumber(self.tabCTb[self.tabIndex+1]) > 0 and tonumber(self.tabCTb[self.tabIndex+1]) <= selectMax then
        slider:setValue(tonumber(self.tabCTb[self.tabIndex+1]))
    else
        slider:setValue(selectMax)
    end

    -- 底下的描述文本
    local descStr = getlocal("newSearch_desc"..self.tabIndex)
    if self.tabIndex >= 2 and self.tabIndex <= 6 then
        descStr = ""
    elseif self.tabIndex == 1 then
        descStr = getlocal("newSearch_desc1",{selectMax})
    end
    if self.tabIndex == 7 or self.tabIndex == 8 or self.tabIndex == 9 then
        G_addWrapLb(bg2, ccp(30, 85), descStr, G_getLS(20,16), self.dialogWidth-180, {anchorCcp=ccp(0, 0.5), childNum=1, lbType="left", fColor=ccc3(190, 190, 190)})
    else
        G_addWrapLb(bg2, ccp(self.dialogWidth/2, 35), descStr, G_getLS(20,16), self.dialogWidth-100, {anchorCcp=ccp(0.5, 0.5), childNum=1, lbType="center", fColor=ccc3(190, 190, 190)})    
    end

    local btnItem
    local function confirm()
        self.tabCTb[self.tabIndex+1] = selectNum            
        if G_checkClickEnable()==false then
            do return end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)
        if selectNum <= 0 then
            smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("ac_siren_shoRd_lb12"),28)
            do return end
        end
        
        local function findRebelCallBack(sData)
            if sData.data and sData.data.near then
                smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("near_allience_focus_success"),28)
                local x = tonumber(sData.data.near.x)
                local y = tonumber(sData.data.near.y)
                -- 定位
                worldScene:focus(x,y,nil,true)
                local function callFun()
                    worldScene:setInfoStationGoFightFun(nil)
                    local baseVo = worldBaseVoApi:getBaseVo(x,y)
                    if baseVo then
                        worldScene:clickIslandHandler(baseVo,self.layerNum+2)
                    end
                end
                local baseVo = worldBaseVoApi:getBaseVo(x,y)
                if baseVo then
                    worldScene:clickIslandHandler(baseVo,self.layerNum+2)
                else
                    worldScene:setInfoStationGoFightFun(callFun)
                end
            end
        end

        if self.tabIndex >= 2 and self.tabIndex <= 6 then --五种矿
            local typeTb = {0,1,4,3,2,5}
            local function callBack(fn,data)
                local ret,sData = base:checkServerData(data)
                if ret==true then
                    findRebelCallBack(sData)
                end
            end
            socketHelper:map_newsearch(1,typeTb[self.tabIndex],selectNum,callBack)
        elseif self.tabIndex == 1 then
            local function callBack(fn,data)
                local ret,sData = base:checkServerData(data)
                if ret==true then
                    findRebelCallBack(sData)
                end
            end
            socketHelper:map_newsearch(2,1,selectNum,callBack)
        elseif self.tabIndex == 7 then
            -- 当前使用第几次
            local nearCfg = nearSearchCfg.targetFocus[1]
            local useNum = nearSearchVoApi:getFuncUseCount(nearCfg.funcId) + 1
            -- 消耗封顶
            local costMaxNum = #(nearCfg.cost.num)
            if costMaxNum<useNum then
                useNum = costMaxNum
            end
            local costNum = nearCfg.cost.num[useNum]
            -- 军团贡献不足
            if self:checkAllianceDonate(costNum)==false then
                smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("near_alliance_donate_not_enough",{getlocal("sample_prop_name_974")}),28)
                do return end
            end
            local function goToFunc()
                local function callBack(fn,data)
                    local ret,sData = base:checkServerData(data)
                    if ret==true then
                        if sData.data and sData.data.near then
                            local useDonate=allianceMemberVoApi:getUseDonate(playerVoApi:getUid())
                            -- 扣除军团贡献
                            allianceMemberVoApi:setUseDonate(playerVoApi:getUid(),useDonate+costNum)
                            -- 搜索次数+1
                            nearSearchVoApi:setFuncUseCount(1,nearSearchVoApi:getFuncUseCount(1)+1)
                            findRebelCallBack(sData)
                            -- self:refreshTab()
                        end
                    end
                end
                socketHelper:findRebelPos(callBack)
            end
            smallDialog:showSureAndCancle("PanelHeaderPopup.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),goToFunc,getlocal("dialog_title_prompt"),getlocal("near_allience_donate_prompt",{costNum}),nil,self.layerNum+1)
        elseif self.tabIndex == 8 or self.tabIndex == 9 then
            local costNum = 1
            local propId = "p"..(3296+self.tabIndex)
            local propNum=bagVoApi:getItemNumId((3296+self.tabIndex)) or 0
            if propNum<costNum then
                smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("near_alliance_donate_not_enough",{getlocal(propCfg[propId].name)}),28)
                do return end
            end
            bagVoApi:showSearchSmallDialog(self.layerNum+1,propId)
            -- if self.parent and self.parent.close then
            --     self.parent:close()
            -- end
        end

        self:close()
    end
    btnItem = GetButtonItem6("newUI_btn12.png",confirm,getlocal("alliance_list_scene_search"),G_getLS(20,16))
    btnItem:setAnchorPoint(ccp(0.5,0.5))
    btnItem:setPosition(G_SW-70,slider:getPositionY()-5)
    local btnMenu = CCMenu:createWithItem(btnItem)
    btnMenu:setPosition(0,0)
    btnMenu:setTouchPriority(-(self.layerNum-1)*20-6)
    bg2:addChild(btnMenu)
    btnItem:setEnabled(true)

    if self.tabIndex >= 7 and self.tabIndex <= 9 then
        local iconScale = 0.35
        -- 道具图片
        local nearCfg = nearSearchCfg.targetFocus[self.tabIndex-6]
        local iconSp = CCSprite:createWithSpriteFrameName(nearCfg.cost.icon)
        iconSp:setAnchorPoint(ccp(0.5,0.5))
        iconSp:setPosition(ccp(G_SW-95,bg2:getContentSize().height/2+50))
        iconSp:setScale(iconScale)
        bg2:addChild(iconSp,2)

        local useNum = nearSearchVoApi:getFuncUseCount(nearCfg.funcId) + 1
        -- 消耗封顶
        local costMaxNum = #(nearCfg.cost.num)
        if costMaxNum<useNum then
            useNum = costMaxNum
        end
        local costNum = nearCfg.cost.num[useNum]
        -- 消耗数量
        local numLb = GetTTFLabelWrap("x"..costNum,20,CCSizeMake(200,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
        numLb:setAnchorPoint(ccp(0,0.5))
        numLb:setPosition(ccp(G_SW-65,bg2:getContentSize().height/2+50))
        bg2:addChild(numLb,1)

        if self.tabIndex == 7 then
            if self:checkAllianceDonate(costNum)==false then
                numLb:setColor(G_ColorRed)
                -- btnItem:setEnabled(false)
            end
        else
            local propNum=bagVoApi:getItemNumId((3296+self.tabIndex)) or 0
            if propNum < 1 then
                numLb:setColor(G_ColorRed)
                -- btnItem:setEnabled(false)
            end
        end
    end

    if self.tabIndex == 7 or self.tabIndex == 8 or self.tabIndex == 9 then
        self.slider:setPosition(9990,9990)
        numBg:setPosition(9990,9990)
    end

    -- 叛军海盗天眼活动图标
    if self.tabIndex == 7 and allianceVoApi:checkIsHasAlliance() == true and acYdczVoApi and acYdczVoApi:isEnd() == false then
        local function gotoActiveYdcz()
            self:close()
            if playerVoApi:isRebelBuffActive() == false then
                activityVoApi:showAcitveMainDialog(3,"ydcz")
            else
                rebelVoApi:showMainDialog(3,3)
            end
        end
        rebelVoApi:getRebelBuffSp(bg2,ccp(G_SW-70,33),2,self.layerNum,gotoActiveYdcz,0.35)
    end
end

-- 初始化内容，继承之后重写这个方法就行
function newNearSearchDialog:initContent()

    local bgWidth = self.contentBg:getContentSize().width
    local bgHeight = self.contentBg:getContentSize().height

    self.closeBtn:setPosition(9999,9999)
    self.bgLayer:setAnchorPoint(ccp(0.5,0))
    self.bgLayer:setOpacity(0)
    self.bgLayer:setPosition(self.dialogWidth/2,0)

    if self.dataTb.item then
    end

    self.tabCTb = nearSearchVoApi:getTabIdx()
    if G_checkShow3kModeBtn() == true then
        self.tabCTb = {}
    end

    if not self.tabCTb[1] or not tonumber(self.tabCTb[1]) or tonumber(self.tabCTb[1]) < 1 or tonumber(self.tabCTb[1]) > 9 then
        self.tabIndex = 1
        self.tabCTb[1] = 1
    else
        self.tabIndex = tonumber(self.tabCTb[1])
    end

    self.tabSelTb = {}
    local tabTb
    local function eventHandler(handler, fn, index, cel)
        if fn == "numberOfCellsInTableView" then
            return 9
        elseif fn == "tableCellSizeForIndex" then
            local rewardCount = SizeOfTable(rewards)
            local tmpSize = CCSizeMake(125,120)
            return tmpSize
        elseif fn == "tableCellAtIndex" then
            local cell = CCTableViewCell:new()
            cell:autorelease()

            local function checkTvScroll()
                if tabTb and tabTb:getScrollEnable() == true and tabTb:getIsScrolled() == false then
                    return true
                else
                    return false
                end
            end

            local function touchTab()
                if checkTvScroll() then
                    self.tabIndex = index+1
                    self:refreshTab()
                    for k, v in pairs(self.tabSelTb) do
                        self.tabSelTb[k]:setVisible((k+1 == self.tabIndex) and true or false)
                    end
                    self.tabCTb[1] = self.tabIndex
                end
            end

            local tabSp = LuaCCSprite:createWithSpriteFrameName("nnsTab_i"..(index+1)..".png",touchTab)
            tabSp:setAnchorPoint(ccp(0.5,0))
            tabSp:setPosition(ccp(125/2,2))
            cell:addChild(tabSp,1)
            tabSp:setTouchPriority(- (self.layerNum - 1) * 20 - 4)

            self.tabSelTb[index] = G_addSp(cell, ccp(125/2,0), "nnsImage_sel.png", {anchorCcp=ccp(0.5,0), childNum=9})

            self.tabSelTb[index]:setVisible((index + 1 == self.tabIndex) and true or false)

            return cell
        elseif fn == "ccTouchBegan" then
            return true
        elseif fn == "ccTouchMoved" then
        elseif fn == "ccTouchEnded" then
        end
    end
    local function callback(...)
        return eventHandler(...)
    end
    local hd = LuaEventHandler:createHandler(callback)
    tabTb = LuaCCTableView:createHorizontalWithEventHandler(hd, CCSizeMake(G_SW,115), nil)
    tabTb:setPosition(ccp(0, 150))
    tabTb:setTableViewTouchPriority(-(self.layerNum - 1) * 20 - 5)
    self.bgLayer:addChild(tabTb, 8)
    tabTb:setMaxDisToBottomOrTop(50)

    G_addSp(self.bgLayer, ccp(0, 205), "nnsImage_bg3.png", {anchorCcp=ccp(0,0.5), childNum=9})
    G_addSp(self.bgLayer, ccp(G_SW, 205), "nnsImage_bg3.png", {anchorCcp=ccp(1,0.5), childNum=9, flipX=true})

    if self.tabIndex > 5 then
        tabTb:recoverToRecordPoint(ccp(-470,0))
    end
    self:refreshTab()

end