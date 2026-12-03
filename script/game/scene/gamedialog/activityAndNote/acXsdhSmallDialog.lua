-- 限时兑换 商店 弹窗 
-- 其他界面内容在火线补给
acXsdhSmallDialog = smallDialog:new()

function acXsdhSmallDialog:new()
	local nc={}
	setmetatable(nc,self)
	self.__index=self
	nc.dialogLayer = nil
    self.itemList = {}
	return nc
end

function acXsdhSmallDialog:init(layerNum)
    self.layerNum = layerNum

    local dialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("newUI_bkg2.png", CCRect(268, 50, 1, 1), function()end)
    self.dialogLayer = CCLayer:create()
    dialogBg:setTouchPriority(-(layerNum - 1) * 20 - 2)
    self.dialogLayer:setBSwallowsTouches(true);
    self.bgLayer = dialogBg
    self.bgSize = CCSizeMake(540, 750)
    self.bgLayer:setContentSize(self.bgSize)
    self:show()
    self.bgLayer:setPosition(getCenterPoint(self.dialogLayer))
    
    -- 背景遮罩
    local function touchLuaSpr()
        self:close()
    end
    
    local touchDialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png", CCRect(10, 10, 1, 1), touchLuaSpr);
    touchDialogBg:setTouchPriority(-(layerNum - 1) * 20 - 2)
    local rect = CCSizeMake(640, G_VisibleSizeHeight)
    touchDialogBg:setContentSize(rect)
    touchDialogBg:setOpacity(180)
    touchDialogBg:setPosition(getCenterPoint(self.dialogLayer))
    self.dialogLayer:addChild(touchDialogBg, 1);
    sceneGame:addChild(self.dialogLayer, layerNum)
    self.dialogLayer:setPosition(ccp(0, 0))
    self.dialogLayer:addChild(self.bgLayer, 2);
    self.dialogLayer:setTouchPriority(-(layerNum - 1) * 20 - 1)

    local closeBtnItem = GetButtonItem("newUI_closeBtn.png","newUI_closeBtn.png","newUI_closeBtn.png",touchLuaSpr,nil,nil,nil)
    closeBtnItem:setAnchorPoint(CCPointMake(0,1))    
    local closeBtn = CCMenu:createWithItem(closeBtnItem)
    closeBtn:setTouchPriority(-(layerNum-1)*20-3)
    closeBtn:setPosition(ccp(self.bgSize.width-closeBtnItem:getContentSize().width - 20,self.bgSize.height - 10))
    dialogBg:addChild(closeBtn)
    
    --------------------------------------------------
    local titleLb = GetTTFLabel(getlocal("ac_xsdh_shop_title"), 24)
    titleLb:setAnchorPoint(ccp(0.5, 0.5))
    self.bgLayer:addChild(titleLb)
    titleLb:setPosition(ccp(self.bgLayer:getContentSize().width / 2, self.bgLayer:getContentSize().height - 25))

    local vo=acXsdhVoApi:getAcVo()
    local function quickFun()
        -- body
    end
    local banner = G_addSp(dialogBg, ccp(270,700), "ac_xshd_banner.png", {anchorCcp=ccp(0.5,1), scale=1, childNum=2, layerNum = self.layerNum, touchNum=3, callFun=quickFun})
    local bkgW=banner:getContentSize().width
    local bkgH=banner:getContentSize().height   
    -- 活动时间
    local acLabel = GetTTFLabel(getlocal("activity_timeLabel"),20)
    acLabel:setAnchorPoint(ccp(1, 0.5))
    acLabel:setPosition(bkgW - 80, bkgH - 20)
    banner:addChild(acLabel)
    acLabel:setColor(ccc3(205, 253, 255))

    local timeStr = activityVoApi:getActivityTimeStr(vo.st,vo.acEt)
    local timeLabel = GetTTFLabel(timeStr,20)
    timeLabel:setAnchorPoint(ccp(1,0.5))
    timeLabel:setPosition(ccp(bkgW - 80, bkgH - 50))
    banner:addChild(timeLabel)

    local function realSwitchSubTab(fn, data)
        local ret, sData = base:checkServerData(data)
        if ret==true and sData.data.xsdh then
            acXsdhVoApi:updateData(sData.data.xsdh)
        end
    end
    -- info 按钮
    G_addInfoBtn(banner, self.layerNum, ccp(bkgW - 25, bkgH - 35), 4, "ac_xsdh_info", {touchNum = 6, childNum=6, anchorCcp=ccp(1, 0.5), paramTb={{},{},{},{},{}}})
  
    -- 描述介绍文本
    G_addWrapLb(banner, ccp(bkgW / 2  - 50, bkgH / 2 + 30), getlocal("ac_xsdh_shop_des"), G_getLS(20, 16), 300, {anchorCcp=ccp(0,1), childNum=2, lbType="left"})
    
    local rd = FormatItem( {xsdh={{p1=1,index=1}}}, true ,true)[1]
    local sp1 = G_addItem(banner, self.layerNum, ccp(banner:getContentSize().width - 150,20), 40, rd, {isNoBg=true, touchNum = 4})
    self.lb1 = G_addLb(banner, ccp(sp1:getPositionX()+sp1:getContentSize().width* 0.5,sp1:getPositionY()), vo.xsdh_p1, 20)

    socketHelper:xsdh_refresh(realSwitchSubTab)
    self.itemList = acXsdhVoApi:getShopItemList()
    local function tvCallBack(...)
        return self:eventHandler(...)
    end
    local hd = LuaEventHandler:createHandler(tvCallBack)
    self.tv = LuaCCTableView:createWithEventHandler(hd,CCSizeMake(540, 460),nil)
    self.tv:setTableViewTouchPriority(-(self.layerNum-1)*20-3)
    self.tv:setPosition(ccp(5,20))
    self.bgLayer:addChild(self.tv,5)

end

function acXsdhSmallDialog:eventHandler(handler,fn,idx,cel)
    local vo=acXsdhVoApi:getAcVo()
    if fn=="numberOfCellsInTableView" then
        return math.ceil(SizeOfTable(self.itemList)/3)
    elseif fn=="tableCellSizeForIndex" then
        return  CCSizeMake(540, 185)
    elseif fn=="tableCellAtIndex" then
        local cell=CCTableViewCell:new()
        cell:autorelease()

        for i = 1 , 3 do
            if i == 1 then
                posx = 90
            elseif i == 2 then
                posx =  265
            else
                posx = 440
            end
            if  idx *3  +i > SizeOfTable(self.itemList) then
                break
            end

            local cfg = self.itemList[idx *3  +i].cfg
            local bgsp =  G_addSp(cell, ccp(posx, 90), "supplyShop_itemBg.png", {anchorCcp=ccp(0.5, 0.5)})
            --添加商品 
            local rd = FormatItem(cfg.r, nil, true)
            local itemW1 = 80
            local midW1 = 10
            local sx = 60

            for k,v in pairs(rd) do
                local icon,iconScale
                local function checkTvScroll()
                    if self.tv:getScrollEnable() == true and self.tv:getIsScrolled() == false then
                        return true
                    else
                        return false
                    end
                end
                icon,iconScale = G_getItemIcon(v,itemW1,true,self.layerNum,checkTvScroll)
                icon:setTouchPriority(-(self.layerNum-1)*20-2)
                icon:setAnchorPoint(ccp(0.5,0))
                icon:setPosition(ccp(70,60))
                bgsp:addChild(icon)
                local numLb=GetTTFLabel("x"..FormatNumber(v.num),22/iconScale)
                numLb:setAnchorPoint(ccp(1,0))
                numLb:setTag(88)
                numLb:setPosition(icon:getContentSize().width-5,5)
                icon:addChild(numLb)

                if v.type == "p" then
                    G_showPropDetail2(v.key,icon,nil,nil,self.layerNum,88,0)
                end
            end

            --限购数量文本
            if cfg.limit ~= nil then
                local limitStr = (cfg.limit - vo.shop[cfg.index]).."/"..cfg.limit
                local limitlb = G_addWrapLb(bgsp, ccp(bgsp:getContentSize().width/2, 50), limitStr, G_getLS(18, 16), 180, {anchorCcp=ccp(0.5,0.5), childNum=2, lbType="center"})
                if cfg.limit <= vo.shop[cfg.index] then
                    limitlb:setColor(ccc3(249, 78, 65))
                end
            end

            local costrd = FormatItem(cfg.need, nil, true)

            local function buyFunc()
                if G_checkClickEnable() == false then
                    do return end
                else
                    base.setWaitTime = G_getCurDeviceMillTime()
                end
                if self.tv:getScrollEnable() == true and self.tv:getIsScrolled() == false then
                    local function sureToBuy(selectNum)
                        local function realSwitchSubTab(fn,data)
                            local ret,sData = base:checkServerData(data)
                            if ret == true and sData.data.xsdh then
                                acXsdhVoApi:updateData(sData.data.xsdh)
                                FormatItem2(sData.data.reward, false ,true)
                                G_dadian2("ac_xsdh_shopbuy_".. cfg.index,selectNum)
                                self:updateUI()
                            end
                            if ret == true and sData.data.accessory then
                                accessoryVoApi:onRefreshData(sData.data.accessory)
                            end
                            if ret == true and sData.data.alien then
                                alienTechVoApi:setTechData(sData.data.alien)
                            end
                        end
                        socketHelper:xsdh_shopbuy(realSwitchSubTab, cfg.index, selectNum)
                    end
            
                    local costTb = {}
                    costTb["xsdh"] = costrd[1].num
                    local maxNum = math.floor(vo.xsdh_p1/costrd[1].num)
                    if cfg.limit ~= nil then
                    if maxNum >  cfg.limit - vo.shop[cfg.index] then
                        maxNum = cfg.limit - vo.shop[cfg.index]
                    end
                end
                smallDialog:showBuyPropsDialogWithSlider(self.layerNum+1, rd[1], costTb,sureToBuy,maxNum) 
                end       
            end

            local buyBtn = G_addBtn(bgsp, self.layerNum, ccp(G_getW(bgsp)/2, 0), "", "supplyShop_btn_itemBuy.png", "supplyShop_btn_itemBuy.png", buyFunc, {touchNum=2, anchorCcp=ccp(0.5, 0), childNum=1})
            
            if cfg.limit ~= nil and cfg.limit <= vo.shop[cfg.index] then
                buyBtn:setEnabled(false)
            end
            local sp1 = G_addItem(buyBtn, self.layerNum, ccp(30,buyBtn:getContentSize().height/2), 30, costrd[1], {isNoBg=true, isShowTip = false})
            local lb1 = G_addLb(buyBtn, ccp(sp1:getPositionX()+sp1:getContentSize().width*0.5,sp1:getPositionY()), costrd[1].num, 20)
            if cfg.limit == nil and costrd[1].num > vo.xsdh_p1 then
                buyBtn:setEnabled(false)
                lb1:setColor(ccc3(249, 78 , 65))
            end

            if cfg.limit ~= nil and cfg.limit <= vo.shop[cfg.index] then
                buyBtn:setEnabled(false)
                lb1:setColor(ccc3(249, 78 , 65))
            end

            if costrd[1].num > vo.xsdh_p1 then
                buyBtn:setEnabled(false)
                lb1:setColor(ccc3(249, 78 , 65))
            end

        end

        return cell
    elseif fn=="ccTouchBegan" then
        isMoved=false
        return true
    elseif fn=="ccTouchMoved" then
        isMoved=true
    elseif fn=="ccTouchEnded"  then
    end
end

function acXsdhSmallDialog:updateUI()
    local vo = acXsdhVoApi:getAcVo()
    if vo ~= nil then      
        if self ~= nil and self.tv ~= nil then -- 如果数据发生了改变并且当前板子还打开着，就要刷新板子
            if self:checkCanRefresh() == true then
                local recordPoint = self.tv:getRecordPoint()
                self.tv:reloadData()
                self.tv:recoverToRecordPoint(recordPoint)
            end
            if self.lb1 and tolua.cast(self.lb1,"CCLabelTTF") then
                self.lb1:setString(vo.xsdh_p1)
            end

        end
    end
end

function acXsdhSmallDialog:dispose()
    self.itemList = nil
    self.lb1 = nil 
    self.tv = nil 
    if self.dialogLayer ~= nil  and tolua.cast(self.dialogLayer,"CCLayer") then
		self.dialogLayer:removeFromParentAndCleanup(true)
		self.dialogLayer=nil
	end
	self = nil
end