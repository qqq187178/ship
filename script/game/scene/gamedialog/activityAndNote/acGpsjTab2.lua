acGpsjTab2={}

function acGpsjTab2:new()
    local nc={}
    setmetatable(nc, self)
    self.__index=self
    self.tabIndex = 1 -- 当前是第几个页签
    self.tabTb={}
    self.canRefresh=true

    CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("public/achhjj.plist")
    return nc
end 

function acGpsjTab2:init(layerNum,parent)
    self.bgLayer=CCLayer:create()
    self.layerNum=layerNum
    self.parent=parent
    self.cellHeight = 251

    self:initTableView()
    return self.bgLayer
end

function acGpsjTab2:initTableView()
    local acVo = acGpsjVoApi:getAcVo()
    local shopsGroupData = acGpsjVoApi:getTotalShopTabCount()
    local totalGroupCount = #shopsGroupData -- 当前分组数量
    self.groupIndex = shopsGroupData[self.tabIndex] -- 当前选中的是第几组商品

	local sy = G_SH - 160 - 150
    local fontSize = G_getLS(20, 16)

    -- banner
    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
	local bkg = G_addSp_noPlist(self.bgLayer, "public/acGpsj/ac_gpsj_bannerBkg1.jpg", ccp(G_VisibleSizeWidth*0.5,sy + 5), {anchorCcp=ccp(0.5,1), childNum=1, touchNum=4, layerNum=self.layerNum})
	CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)

    -- 刷新时间
    local refreshLeftTime = acGpsjVoApi:getShopRefreshTime(self.groupIndex)
    local timeStr = getlocal("ac_gpsj_lb10", {G_getCountdownTimeStr(refreshLeftTime)})
	local timebg=G_addScale9Sp(self.bgLayer, ccp(G_VisibleSizeWidth/2, sy), "acHhjj_kuang3.png", CCRect(15,23,1,1), CCSizeMake(G_getW(bkg) - 20 , 60), {anchorCcp=ccp(0.5,1), childNum=2} )
    self.refreshTimeLb = G_addWrapLb(timebg, ccp(G_getW(timebg)/2, G_getH(timebg)/2), getlocal("allianceDomain_autoRefreshTime")..timeStr, fontSize, timebg:getContentSize().width - 20, {anchorCcp=ccp(0.5, 0.5), lbType="center"})
    -- i
    G_addInfoBtn(timebg, self.layerNum, ccp(G_getW(timebg) - 25, G_getH(timebg)/2), 3, "ac_gpsj_tab2_info", {childNum=5, anchorCcp=ccp(1, 0.5), paramTb={}})

    -- tab按钮
    local contentPosY = bkg:getPositionY() - G_getH(bkg) - 5

    local btnW=101
    local midW=10
    local sx=G_getCenterSx(G_SW, btnW, totalGroupCount, midW)
    local btnPosY=contentPosY - btnW/2

    for i=1,totalGroupCount do
        local opacity1=self.tabIndex==i and 0 or 255
        local opacity2=self.tabIndex==i and 255 or 0
        local function clkTabFun(a,b,tag)
            if tag==self.tabIndex then
                do return end
            end
            self.tabTb[self.tabIndex][1]:setOpacity(255)
            self.tabTb[self.tabIndex][2]:setOpacity(0)

            self.tabIndex = tag
            self.groupIndex = shopsGroupData[tag]
            
            self.tabTb[self.tabIndex][1]:setOpacity(0)
            self.tabTb[self.tabIndex][2]:setOpacity(255)

            self:updateUI(true)
        end

        local dataCfg = acGpsjVoApi:getShopCfg(shopsGroupData[i])
        local rewardType = dataCfg.shopList[shopsGroupData[i]][1].rewardType
        local btnX=sx + (i-1)*(btnW + midW)

        local picStr1 = "ac_gpsj_rewardType_down_"..rewardType..".png"
        local picStr2 = "ac_gpsj_rewardType_"..rewardType..".png"

        local btn1=G_addSp(self.bgLayer, ccp(btnX, btnPosY), picStr1, {layerNum=self.layerNum+1, touchNum=6, callFun=clkTabFun, anchorCcp=ccp(0.5, 0.5), tag=i, opacity=opacity1})
        local btn2=G_addSp(self.bgLayer, ccp(btnX, btnPosY), picStr2, {layerNum=self.layerNum+1, touchNum=6, callFun=clkTabFun, anchorCcp=ccp(0.5, 0.5), tag=i, opacity=opacity2})
        table.insert(self.tabTb, {btn1, btn2})
    end


    local blackPosY = 10
    local blackHeight = btnPosY - btnW/2 - blackPosY
    local lbHeight = 50

    -- tv下面的黑背景
    local tvBg = G_addScale9Sp(self.bgLayer, ccp(5, blackPosY), "BlackAlphaBg.png", CCRect(10, 10, 1, 1), CCSizeMake(G_SW - 10, blackHeight), {anchorCcp=ccp(0, 0), opacity=180, childNum=1})
    self.tvBg = tvBg
    -- 积分值
    local coinCount = acGpsjVoApi:getTotalCoin(self.groupIndex)
    self.coinLb = G_addLb(tvBg, ccp(G_getW(tvBg) - 10, G_getH(tvBg) - lbHeight/2), "x"..coinCount, 22, {anchorCcp=ccp(1, 0.5)})

    -- 狗牌图标
    local picStr = "acGpsj_icon_c"..self:getRewardType()..".png"
    self.coinSp = G_addSp(tvBg, ccp(self.coinLb:getPositionX() - G_getW(self.coinLb), self.coinLb:getPositionY()), picStr, {anchorCcp=ccp(1, 0.5), scale = 0.5})

    local tvPosY = 10
    self.tvH = blackHeight - tvPosY - lbHeight
    -- tv
    local function callBack(...)
        return self:eventHandler(...)
    end
    local hd = LuaEventHandler:createHandler(callBack)
    self.tv = LuaCCTableView:createWithEventHandler(hd, CCSizeMake(G_SW, self.tvH), nil)
    self.tv:setTableViewTouchPriority(-(self.layerNum - 1) * 20 - 3)
    self.tv:setAnchorPoint(ccp(0, 0))
    self.tv:setPosition(ccp(0, tvPosY))
    self.tv:setMaxDisToBottomOrTop(10)
    tvBg:addChild(self.tv, 1)

end

function acGpsjTab2:getRewardType()
    local dataCfg = acGpsjVoApi:getShopCfg(self.groupIndex)
    return dataCfg.shopList[self.groupIndex][1].rewardType
end

function acGpsjTab2:getItemRewardNum()
    local dataCfg = acGpsjVoApi:getShopCfg(self.groupIndex)
    local itemList = dataCfg.shopList[self.groupIndex]
    return #itemList
end

function acGpsjTab2:eventHandler(handler,fn,idx,cel)
    local awardHeight = 130
    if fn=="numberOfCellsInTableView" then
        return math.ceil(self:getItemRewardNum()/3)
    elseif fn=="tableCellSizeForIndex" then
        return CCSizeMake(G_VisibleSizeWidth,self.cellHeight)
    elseif fn=="tableCellAtIndex" then
        local cell=CCTableViewCell:new()
        cell:autorelease()

        -- 狗牌数量
        local coinCount = acGpsjVoApi:getTotalCoin(self.groupIndex)
        local rewardType = self:getRewardType() -- 狗牌种类
        for i=1,3 do
            local thisNum = idx*3+i
            local shopSellList,itemCost,itemCount = acGpsjVoApi:shopSell(thisNum, self.groupIndex)
            if shopSellList == nil then
                break
            end
			-- 奖励背景
			local tbBgName = "ac_gpsj_tab2_cellBg.png"
			local btnStr, btnStr1 = "ac_common_btn13.png", "ac_common_btn14.png"

			local tbBg = CCSprite:createWithSpriteFrameName(tbBgName)
			--取余（列），确定每个元素位置
			local remainder = i%3
			local bgHeight = self.cellHeight-10
			if remainder==1 then
				tbBg:setAnchorPoint(ccp(0,1))
				tbBg:setPosition(ccp(10,self.cellHeight))
			elseif remainder==2 then
				tbBg:setAnchorPoint(ccp(0.5,1))
				tbBg:setPosition(ccp(G_SW/2,self.cellHeight))
			else
				tbBg:setAnchorPoint(ccp(1,1))
				tbBg:setPosition(ccp(G_SW - 10,self.cellHeight))
			end
			cell:addChild(tbBg)
			local tbBgWidth = G_getW(tbBg)
			local fontSize = G_getLS(20, 16)

		    --购买限制

			local fontColor1
			
			if acGpsjVoApi:shopIsNotFinish(thisNum, self.groupIndex) then
				fontColor1 = G_ColorWhite
			else
				fontColor1 = G_ColorRed
			end
			local title = G_addWrapLb(tbBg, ccp(tbBgWidth/2, G_getH(tbBg) - G_getLS(10, 5)), acGpsjVoApi:limitedPurchaseQuantityDes(thisNum, self.groupIndex), fontSize, G_getW(tbBg) - 10, {fColor=fontColor1,anchorCcp=ccp(0.5, 1), lbType="center"})

	    	local function showTip()
				if self and self.tv and self.tv:getScrollEnable()==true and self.tv:getIsScrolled()==false then
					return true
				end
				return false
			end            

            local icon, iconScale = G_getItemIcon(shopSellList[1], 80, true, self.layerNum + 1, showTip,nil,nil,nil,nil,nil,80)
			icon:setTouchPriority(-(self.layerNum-1)*20-2)
			icon:setAnchorPoint(ccp(0.5, 1))
            icon:setPosition(ccp(tbBgWidth/2, title:getPositionY() - G_getH(title) - G_getLS(10, 5)))
			if shopSellList[1].type=="p" then
				G_showPropDetail2(shopSellList[1].key,icon,nil,nil,self.layerNum,nil,0)
			end
			tbBg:addChild(icon, 1)
			
			local numLb=GetTTFLabel("x"..FormatNumber(shopSellList[1].num),20/iconScale)
			numLb:setAnchorPoint(ccp(1,0))
			numLb:setPosition(icon:getContentSize().width-5,5)
			icon:addChild(numLb, 4)
			
            -- 狗牌图标
            local spScale = 0.3
			local goldIcon = CCSprite:createWithSpriteFrameName("acGpsj_icon_c"..rewardType..".png")
			goldIcon:setAnchorPoint(ccp(0.5, 1))
            goldIcon:setPosition(ccp(tbBg:getContentSize().width/2-35,93))
            goldIcon:setScale(spScale)
			tbBg:addChild(goldIcon)

			-- 钻石数量
            local costDes = GetTTFLabel(itemCost,22)
            costDes:setAnchorPoint(ccp(0, 1))
			costDes:setPosition(ccp(goldIcon:getPositionX()+goldIcon:getContentSize().width*spScale/2+2,90))
			tbBg:addChild(costDes)
			
            if coinCount >= itemCost then
		    	costDes:setColor(G_ColorGreenNew)
			else
				costDes:setColor(G_ColorRed)
			end

			local purchaseNum=acGpsjVoApi:purchaseQuantity(thisNum, self.groupIndex)

			local function secondConfirm(num)
				local shopNum = num
				local function secondTipFunc(sbFlag)
					local keyName = "active.gpsj"
	                local sValue=base.serverTime .. "_" .. sbFlag
	                G_changePopFlag(keyName,sValue)
	            end

	            local function confirmHandler(num)
	            	if self.tv:getScrollEnable()==true and self.tv:getIsScrolled()==false then
		                local function refreshFunc(reward)
                            self:updateUI()
							
		                    -- 此处加弹板
		                    if reward then
		                        G_showRewardTip(reward, true)
							end
							
		                end
		                -- 兑换逻辑
		                acGpsjVoApi:gpsjShop(refreshFunc,self.groupIndex,thisNum,shopNum)
            		end
                end
	            local keyName = "active.gpsj"
	            if G_isPopBoard(keyName) then
                	G_showSecondConfirm(self.layerNum+2,true,true,getlocal("dialog_title_prompt"),getlocal("ac_gpsj_lb13",{num*itemCost, num, shopSellList[1].name, getlocal("acGpsj_propName_c"..rewardType)}),true,confirmHandler,secondTipFunc)
					do return end
				else
					confirmHandler(num)
				end
			end

			local function showBuyDialog()
        		if coinCount < itemCost then -- 狗牌数量不足
                    smallDialog:showTipsDialog("PanelPopup.png", CCSizeMake(500, 400), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), getlocal("ac_gpsj_lb8", {getlocal("acGpsj_propName_c"..rewardType)}), 28)
                    do return end
				else
					-- 批量购买弹板 
					local costTb = {}
                    costTb["gpsj_"..rewardType] = itemCost
                    local maxBuyNum=math.min(itemCount-purchaseNum, math.floor(coinCount/itemCost))
					smallDialog:showBuyPropsDialogWithSlider(self.layerNum+2,shopSellList[1],costTb,secondConfirm,maxBuyNum)
        		end
            end
			local lotteryBtn=GetButtonItem(btnStr,btnStr1,btnStr1,showBuyDialog,nil,getlocal("code_gift"),fontSize,11)
		    local lotteryMenu=CCMenu:createWithItem(lotteryBtn)
		    lotteryMenu:setTouchPriority(-(self.layerNum-1)*20-2)
		    lotteryMenu:setAnchorPoint(ccp(0.5,1))
		    lotteryMenu:setPosition(ccp(tbBg:getContentSize().width/2,35))
		    tbBg:addChild(lotteryMenu)

		    lotteryBtn:setEnabled(acGpsjVoApi:shopIsNotFinish(thisNum, self.groupIndex))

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

function acGpsjTab2:tick()
    local leftTime = acGpsjVoApi:getShopRefreshTime(self.groupIndex)
    if leftTime <= 0 then
        self:refreshData()
    end
    if self.refreshTimeLb then
        local timeStr = getlocal("ac_gpsj_lb10", {G_getCountdownTimeStr(leftTime)})
        self.refreshTimeLb:setString(timeStr)
    end
end

function acGpsjTab2:refreshData()
    if self.canRefresh == true then
        local function requestCallback()
            self:updateUI(true)
            self.canRefresh=false
        end
        acGpsjVoApi:requestInitData(requestCallback)
    end
end

function acGpsjTab2:updateUI(resetTvPos)
    if self ~= nil and self.tv ~= nil then
        if resetTvPos == true then
            self.tv:reloadData()
        else
            local recordPoint=self.tv:getRecordPoint()
            self.tv:reloadData()
            self.tv:recoverToRecordPoint(recordPoint)
        end
    end

    -- 积分值
    if self.coinLb then
        local coinCount = acGpsjVoApi:getTotalCoin(self.groupIndex)
        self.coinLb:setString("x"..coinCount)
    end

    -- 狗牌图标
    if self.coinSp ~= nil then
        self.coinSp:removeFromParentAndCleanup(true)
        self.coinSp=nil
    end
    local picStr = "acGpsj_icon_c"..self:getRewardType()..".png"
    self.coinSp = G_addSp(self.tvBg, ccp(self.coinLb:getPositionX() - G_getW(self.coinLb), self.coinLb:getPositionY()), picStr, {anchorCcp=ccp(1, 0.5), scale = 0.5})    
end

function acGpsjTab2:dispose()
    self.groupIndex = nil
    self.tv = nil
    self.tabTb = nil
    self.layerNum = nil
    self.tvH = nil
    self.tvBg = nil
    self.cellHeight = nil
    self.canRefresh = nil
    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer=nil
    end
end
