require "luascript/script/game/gamemodel/activity/acFirstRechargeVoApi"

-- 充值界面的Tab
rechargeTabNew={}

function rechargeTabNew:new()
	local nc={}
	setmetatable(nc,self)
	self.__index=self

	self.parent=nil
	self.bgLayer=nil
	self.firstRechargeLabel=nil
	self.tv=nil
	self.layerNum=nil
	self.gems=0
	self.selectIndex=2
	self.rechargeBtn=nil
	self.isFirstRecharge=false
    self.topforbidSp=nil
	self.bottomforbidSp=nil --底部遮挡层
	self.monthCardOpen=false
    self.refreshFirst = nil --首充活动刷新
	return nc
end



function rechargeTabNew:init(layerNum,parent,size)
	self.layerNum=layerNum
	self.parent=parent
	self.bgLayer=CCLayer:create()
	self.bgLayer:setContentSize(size)

    
    local firstRechargeVo = activityVoApi:getActivityVo("firstRecharge")
    if firstRechargeVo ~= nil and activityVoApi:isStart(firstRechargeVo) == true then
	    local buygems=playerVoApi:getBuygems()
	    if buygems==0 then
	    	self.isFirstRecharge=true
	    elseif buygems>0 then
		    self.isFirstRecharge=false
	    end
    end
	
	local hotSellCfg=playerCfg.recharge.hotSell
	self.selectIndex=tonumber(hotSellCfg[1])
	
	-- 查看是否开启军需卡功能（月卡）
	if(base.monthlyCardOpen==1 and platCfg.monthlyCardCfg[G_curPlatName()])then
		self.monthCardOpen = true
	end

    self:doUserHandler()
    self:initTableView()

	local function forbidClick()
	end
	local capInSet1 = CCRect(20, 20, 10, 10)

    self.topforbidSp=LuaCCScale9Sprite:createWithSpriteFrameName("panelItemBg.png",capInSet1,forbidClick)
    self.topforbidSp:setTouchPriority(-(layerNum-1)*20-3)
    self.topforbidSp:setAnchorPoint(ccp(0.5,1))
    self.topforbidSp:setContentSize(CCSize(G_VisibleSizeWidth,G_VisibleSizeHeight-self.bgLayer:getContentSize().height))
    self.topforbidSp:setPosition(self.bgLayer:getContentSize().width/2,G_VisibleSizeHeight)
    self.bgLayer:addChild(self.topforbidSp)
    self.topforbidSp:setVisible(false)

	self.bottomforbidSp=LuaCCScale9Sprite:createWithSpriteFrameName("panelItemBg.png",capInSet1,forbidClick)
	self.bottomforbidSp:setTouchPriority(-(layerNum-1)*20-3)
	self.bottomforbidSp:setAnchorPoint(ccp(0,0))
	self.bottomforbidSp:setVisible(false)
	self.bgLayer:addChild(self.bottomforbidSp)
	local tvX,tvY=self.tv:getPosition()
    self.bottomforbidSp:setContentSize(CCSizeMake(self.bgLayer:getContentSize().width,tvY))

    if acScfbVoApi  and acScfbVoApi:isEnd() == false then -- 活动开启 刷新一下购买信息
    
        self:refreshFirstIcon()

        -- 添加一个事件监听器
        local  function refreshFirst(event, data)
            self:refreshFirstIcon()
        end
        self.refreshFirst = refreshFirst
        eventDispatcher:addEventListener("recharge_first_refresh", refreshFirst)
    end

	return self.bgLayer
end

--设置对话框里的tableView
function rechargeTabNew:initTableView()
	local function callBack(...)
		return self:eventHandler(...)
	end
	local tvHight = G_VisibleSizeHeight-430 --360
	local tvPosY = 120
	if self.monthCardOpen then
		tvHight = tvHight - 80
	end
	local hd= LuaEventHandler:createHandler(callBack)
	self.tv=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(self.bgLayer:getContentSize().width-20,tvHight),nil)
	self.bgLayer:setTouchPriority(-(self.layerNum-1)*20-1)
	self.tv:setTableViewTouchPriority(-(self.layerNum-1)*20-3)
	self.tv:setAnchorPoint(ccp(0,1))
	self.tv:setPosition(ccp(10,tvPosY))
    self.bgLayer:addChild(self.tv)
	self.tv:setMaxDisToBottomOrTop(110)
end

function rechargeTabNew:initFirstRecharge()
	local firstRechargeBg = CCSprite:createWithSpriteFrameName("firstRechargeBg.png")

    local firstRechargeTitle = CCSprite:createWithSpriteFrameName("firstRechargeTitle.png")
    firstRechargeTitle:setAnchorPoint(ccp(0,1))
    firstRechargeTitle:setPosition(10, firstRechargeBg:getContentSize().height - 10)
    firstRechargeBg:addChild(firstRechargeTitle)
    
    local firstRechargeValue = CCSprite:createWithSpriteFrameName("firstRechargeValue.png")
    firstRechargeValue:setAnchorPoint(ccp(0,1))
	firstRechargeValue:setPosition(10, firstRechargeBg:getContentSize().height - 15 -firstRechargeTitle:getContentSize().height)
    firstRechargeBg:addChild(firstRechargeValue)
    


    local firstGift=playerCfg.recharge.firstChargeGift
    if base.armor==1 then
        firstGift=playerCfg.armor_recharge.firstChargeGift
    end
	local giftData=FormatItem(firstGift,true)
	local tempHeight = 0
	for k,v in pairs(giftData) do
		if v and v.pic and v.name then
			local awidth = (k-1)*95 + 55--k*(130+15)-37-27
			local aheight =35
			local function showInfoHandler()
				-- 0604添加tv拖动判断
                if self.tv:getScrollEnable()==true and self.tv:getIsScrolled()==false then
					if G_checkClickEnable()==false then
						do
							return
						end
					else
						base.setWaitTime=G_getCurDeviceMillTime()
					end
					if v and v.name and v.pic and v.num and v.desc then
						if v.key=="gems" or v.key=="gem" then
						else
							require "luascript/script/componet/propInfoDialog"
	                        propInfoDialog:create(sceneGame,v,self.layerNum+1)
						end
					end
				end
			end
            local icon
            if v.key=="gems" or v.key=="gem" then
                icon=LuaCCSprite:createWithSpriteFrameName(v.pic,showInfoHandler)
            else
                icon=G_getItemIcon(v,100,true,self.layerNum)
            end
			--local icon = LuaCCSprite:createWithSpriteFrameName(v.pic,showInfoHandler)
			icon:setAnchorPoint(ccp(0.5,0.5))
			icon:setPosition(ccp(awidth,aheight+80))
			firstRechargeBg:addChild(icon,1)
			if icon:getContentSize().width>75 then
				icon:setScaleX(75/icon:getContentSize().width)
				icon:setScaleY(75/icon:getContentSize().height)
			end
			icon:setTouchPriority(-(self.layerNum-1)*20-2)

			
			local nameLable = GetTTFLabelWrap(v.name.." x"..v.num,G_getLS(20,16),CCSizeMake(100,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentTop)
			if k==1 then
                local  name = getlocal("doubleGems")
                  if acFirstRechargeVoApi:getMulGems() and acFirstRechargeVoApi:getMulGems()>1 then
                    if G_curPlatName()=="9009001" or G_curPlatName()=="9009002" or G_curPlatName()=="9009005" then
                        name=tostring(acFirstRechargeVoApi:getMulGems()*100).."% Бонус"
                    else
                        name = getlocal("firstRechargeGems",{acFirstRechargeVoApi:getMulGems()+1})
                    end
                  end
				nameLable = GetTTFLabelWrap(name,G_getLS(20,16),CCSizeMake(100,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentTop)
			end
			nameLable:setAnchorPoint(ccp(0.5,1))
			nameLable:setPosition(ccp(awidth,aheight+40))
			firstRechargeBg:addChild(nameLable,1)

			if v.key=="gems" or v.key=="gem" then
				G_addRectFlicker(icon,1.4,1.4)
			end

			-- nameLable:setColor(G_ColorYellowPro)
			if tempHeight<aheight+35+nameLable:getContentSize().height then
				tempHeight = aheight+35+nameLable:getContentSize().height
			end
		end
	end
	return firstRechargeBg
end

--这里是tableView的详细逻辑 handler:方法索引  fn:方法名 idx:cell索引 cel:cell
function rechargeTabNew:eventHandler(handler,fn,idx,cel)
    if fn=="numberOfCellsInTableView" then
        local num
        if G_curPlatName()=="9008001" or G_curPlatName()=="9008002" or G_curPlatName()=="9015001" or G_curPlatName()=="9015002" or G_curPlatName()=="9015004" then
            if self.isFirstRecharge==true then
                num=2
            else
                num=1
            end
        else
            local sortCfg=playerCfg.recharge.indexSort
            num=math.ceil(SizeOfTable(sortCfg)/2)
        end

        return num
    elseif fn=="tableCellSizeForIndex" then
        local tmpSize=CCSizeMake(self.bgLayer:getContentSize().width-20,230)
        if self.isFirstRecharge==true then
            if idx==0 then
                if self:isShowOtherRecharge()==true then
                    tmpSize=CCSizeMake(self.bgLayer:getContentSize().width-20,275+230+120*4)
                else
                    tmpSize=CCSizeMake(self.bgLayer:getContentSize().width-20,275+230)
                end
            end
        else
            if idx==0 then
                if self:isShowOtherRecharge()==true then
                    tmpSize=CCSizeMake(self.bgLayer:getContentSize().width-20,275 + 120*4)
                end
            end
        end
        return tmpSize
    elseif fn=="tableCellAtIndex" then
        local cell=CCTableViewCell:new()
        cell:autorelease()
        
        if G_curPlatName()=="9008001" or G_curPlatName()=="9008002" or G_curPlatName()=="9015001" or G_curPlatName()=="9015002" or G_curPlatName()=="9015004" then
            if self.isFirstRecharge==true then
                if idx==0 then
                    local firstRechargeBg=self:initFirstRecharge()
                    -- 如果开启军需卡，则缩放cellWidth
                    if self.monthCardOpen == true then
                        firstRechargeBg:setScaleX(0.98)
                        firstRechargeBg:setPosition(ccp(8,230))
                        if base.dailyvipOpen == 1 then
                            firstRechargeBg:setPosition(ccp(8,199))
                        end
                    else
                        firstRechargeBg:setPosition(ccp(0,230))
                        if base.dailyvipOpen == 1 then
                            firstRechargeBg:setPosition(ccp(0,199))
                        end
                    end
                    firstRechargeBg:setAnchorPoint(ccp(0,0))
                    cell:addChild(firstRechargeBg,1)
                end
            end

        else
            if idx==0 and self:isShowOtherRecharge()==true then
                for i=1,4 do
                    local function rechargeClick()
                        if self.tv:getScrollEnable()==true and self.tv:getIsScrolled()==false then
                            PlayEffect(audioCfg.mouseClick)
                            require "luascript/script/game/scene/gamedialog/vipDialog/otherRechargeDialog"
                            local vd1 = otherRechargeDialog:new(i)
                            local vd = vd1:init("panelBg.png",true,CCSizeMake(768,800),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),{},nil,nil,"Top Up",true,self.layerNum+1)
                            sceneGame:addChild(vd,self.layerNum+1)
                        end
                    end
                    local otherRechargeSP = LuaCCSprite:createWithFileName("in/otherRecharge"..i..".jpg",rechargeClick)
                    otherRechargeSP:setTouchPriority(-(self.layerNum-1)*20-2)
                    otherRechargeSP:setPosition(ccp(0,230+120*(i - 1)))
                    otherRechargeSP:setAnchorPoint(ccp(0,0))
                    cell:addChild(otherRechargeSP,1)
                end
            end
            local num = 0
            if self:isShowOtherRecharge()==true then
                num = 4
            end

            if self.isFirstRecharge==true then
                if idx==0 then
                    local firstRechargeBg=self:initFirstRecharge()
                    -- 如果开启军需卡，则缩放cellWidth
                    if self.monthCardOpen == true then
                        firstRechargeBg:setScaleX(0.98)
                        firstRechargeBg:setPosition(ccp(8,230 + 120*num))
                        if base.dailyvipOpen == 1 then
                            firstRechargeBg:setPosition(ccp(8,199+ 120*num))
                        end
                    else
                        firstRechargeBg:setPosition(ccp(0,230 + 120*num))
                        if base.dailyvipOpen == 1 then
                            firstRechargeBg:setPosition(ccp(0,199+ 120*num))
                        end
                    end
                    firstRechargeBg:setAnchorPoint(ccp(0,0))
                    cell:addChild(firstRechargeBg,1)
                end
            end
            
            local maxNum = 2--一行显示的个数

            local sortCfg=playerCfg.recharge.indexSort

            if idx == math.ceil(SizeOfTable(sortCfg)/2) - 1 then
                maxNum = SizeOfTable(sortCfg) - idx * 2 -- 最后一行剩余的显示个数
            end

            for i=1,maxNum do
                local index=idx * 2 + i
                local rect = CCRect(0, 0, 50, 50)
                local capInSet = CCRect(20, 20, 10, 10)
                local function cellClick(hd,fn,index1)
                    if self.tv and self.tv:getScrollEnable()==true and self.tv:getIsScrolled()==false then
                        PlayEffect(audioCfg.mouseClick)
                        self.lastSelectIndex = self.selectIndex 
                        self.selectIndex=tonumber(index1)-1000
                        local recordPoint = self.tv:getRecordPoint()
                        self.tv:reloadData()
                        self.tv:recoverToRecordPoint(recordPoint)
                    end
                end
                
                local vipRechargeSprie
                local vipRechargeSprie_selectBg = LuaCCScale9Sprite:createWithSpriteFrameName("rechargeNormalBg_select.png", CCRect(20, 20, 20, 20), function () end)
                vipRechargeSprie_selectBg:setVisible(false)
                if self.selectIndex==index then
                    vipRechargeSprie=LuaCCSprite:createWithSpriteFrameName("rechargeNormalBg_"..index..".png",cellClick)
                    vipRechargeSprie_selectBg:setVisible(true)
                    -- local function callBack()
                    --     vipRechargeSprie:stopAllActions()
                    -- end
                    -- local callFunc=CCCallFunc:create(callBack)
                   
                    -- local scaleToBig=CCScaleTo:create(0.25, 1.1)
                    -- vipRechargeSprie:runAction(scaleToBig)
                else
                    vipRechargeSprie=LuaCCSprite:createWithSpriteFrameName("rechargeNormalBg_"..index..".png",cellClick)
                    if self.lastSelectIndex and self.lastSelectIndex == index then
                    --     vipRechargeSprie:setScale(1.1)
                    --    local scaleToSmall=CCScaleTo:create(0.25, 1)
                       vipRechargeSprie_selectBg:setVisible(false)
                       -- vipRechargeSprie:runAction(scaleToSmall)
                    end
                end
                -- 如果开启军需卡，则缩放cellWidth
                if i == 1 then
                    vipRechargeSprie:setPosition(ccp((self.bgLayer:getContentSize().width-20)/2 - vipRechargeSprie:getContentSize().width/2-2,7+vipRechargeSprie:getContentSize().height/2))
                    if base.dailyvipOpen == 1 then
                        vipRechargeSprie:setPosition(ccp((self.bgLayer:getContentSize().width-20)/2 - vipRechargeSprie:getContentSize().width/2-2,7+vipRechargeSprie:getContentSize().height/2-30))
                    end
                else
                    vipRechargeSprie:setPosition(ccp((self.bgLayer:getContentSize().width-20)/2 + vipRechargeSprie:getContentSize().width/2+2,7+vipRechargeSprie:getContentSize().height/2))
                    if base.dailyvipOpen == 1 then
                        vipRechargeSprie:setPosition(ccp((self.bgLayer:getContentSize().width-20)/2 + vipRechargeSprie:getContentSize().width/2+2,7+vipRechargeSprie:getContentSize().height/2-30))
                    end
                end
                
                
                vipRechargeSprie:ignoreAnchorPointForPosition(false)
                vipRechargeSprie:setAnchorPoint(ccp(0.5,0.5))
                vipRechargeSprie:setIsSallow(false)
                vipRechargeSprie:setTouchPriority(-(self.layerNum-1)*20-2)
                vipRechargeSprie:setTag(1000+index)
                cell:addChild(vipRechargeSprie)

                local  tmpStoreCfg=G_getPayCfg("platCfgStoreCfg")
                if tmpStoreCfg==nil then
                        tmpStoreCfg=localCfg
                end

                local mType=tmpStoreCfg["moneyType"][GetMoneyName()]
                local mPrice=tmpStoreCfg["money"][GetMoneyName()][index]
                local priceStr =getlocal("buyGemsPrice2",{mType,mPrice})
                if G_isKakao()==true then
                    priceStr =getlocal("buyGemsPrice2",{mPrice,mType})
                end
                local buyGemsPrice=GetTTFLabel(priceStr,G_t11)
                buyGemsPrice:setAnchorPoint(ccp(0.5,0.5))
                buyGemsPrice:setPosition(ccp(vipRechargeSprie:getContentSize().width/2,20))
                vipRechargeSprie:addChild(buyGemsPrice,1)
                -- buyGemsPrice:setColor(G_ColorGreen)

                -----------------------------------------------------------------
                

                local hotSellCfg=playerCfg.recharge.hotSell
                local bestSellCfg=playerCfg.recharge.bestSell
                local hotIcon,cheapIcon
                local lbSize=G_getLS(G_textSize,15)

                for k,v in pairs(hotSellCfg) do
                    if tostring(index)==tostring(v) then
                        hotIcon = CCSprite:createWithSpriteFrameName("chargetip_red.png")
                        hotIcon:setAnchorPoint(ccp(0,0.5))
                        hotIcon:setPosition(ccp(10,vipRechargeSprie:getContentSize().height - 20))
                        vipRechargeSprie:addChild(hotIcon)

                       local hotText=getlocal("hotSell")
                       --[[ if G_curPlatName()=="9013001" or G_curPlatName()=="9013002" then
                            hotText="حزمة رمضان القيمة"
                        end--]]
                        local hotStr=GetTTFLabel(hotText,lbSize)
                        hotStr:setAnchorPoint(ccp(0,0.5))
                        hotStr:setPosition(ccp(15,hotIcon:getContentSize().height/2))
                        hotIcon:addChild(hotStr,1)
                        hotStr:setColor(ccc3(252, 244, 189))

                    end
                end
                for k,v in pairs(bestSellCfg) do
                    
                    if tostring(index)==tostring(v) then
                        cheapIcon = CCSprite:createWithSpriteFrameName("chargetip_yellow.png")
                        cheapIcon:setAnchorPoint(ccp(0,0.5))
                        cheapIcon:setPosition(ccp(10,vipRechargeSprie:getContentSize().height - 20))
                        vipRechargeSprie:addChild(cheapIcon)
                        
                        local cheapStr=GetTTFLabel(getlocal("best"),lbSize)
                        cheapStr:setAnchorPoint(ccp(0,0.5))
                        cheapStr:setPosition(ccp(15,cheapIcon:getContentSize().height/2))
                        cheapIcon:addChild(cheapStr,1)
                        cheapStr:setColor(ccc3(252, 244, 189))

                        isShowBestSell = true
                    end
                end
                -----------------------------------------------------------------
                --首充翻倍显示
                if acScfbVoApi then 
                    local acvo = acScfbVoApi:getAcVo()
                    local endSample
                    if acvo then
                        endSample = acScfbVoApi:isEnd()
                    end
                    local isBuy = false
                    if acvo then 
                        if acvo.buytb and #acvo.buytb > 0 then
                            for i = 1, #acvo.buytb do
                                if tonumber(acvo.buytb[i]) == tonumber(tmpStoreCfg["gold"][index]) then
                                    isBuy = true
                                    do break end
                                end
                            end
                        end
                    end
                    if endSample ~= nil  and  endSample == false and isBuy == false then
                        acScfbVoApi:addGcmIcon(vipRechargeSprie, tmpStoreCfg["gold"][index], lbSize)
                    end

                end

                vipRechargeSprie_selectBg:setContentSize(CCSizeMake(vipRechargeSprie:getContentSize().width, vipRechargeSprie_selectBg:getContentSize().height + 6))
                vipRechargeSprie_selectBg:setAnchorPoint(ccp(0.5,0.5))
                if i == 1 then
                    vipRechargeSprie_selectBg:setPosition(vipRechargeSprie:getContentSize().width/2 + 4,vipRechargeSprie:getContentSize().height / 2)
                else
                    vipRechargeSprie_selectBg:setPosition(vipRechargeSprie:getContentSize().width/2 - 4,vipRechargeSprie:getContentSize().height / 2)
                end
                vipRechargeSprie:addChild(vipRechargeSprie_selectBg)
                

                if tmpStoreCfg["goldPreferential"][index]~="" then
                    
                    local disParent
                    if hotIcon then
                        disParent = hotIcon      
                    elseif cheapIcon then
                        disParent = cheapIcon
                    else
                        disParent = CCSprite:createWithSpriteFrameName("rechargeGreenTip.png")
                        disParent:setAnchorPoint(ccp(1,1))
                        disParent:setPosition(ccp(vipRechargeSprie:getContentSize().width,vipRechargeSprie:getContentSize().height))
                        vipRechargeSprie:addChild(disParent)

                        local discountStr=GetTTFLabel(getlocal("recharge_youhui"),lbSize)
                        discountStr:setAnchorPoint(ccp(0.5,1))
                        discountStr:setPosition(ccp(disParent:getContentSize().width/2,disParent:getContentSize().height - 3))
                        disParent:addChild(discountStr,1)
                        discountStr:setColor(G_ColorYellow)
                    end
                    local buyGemsDiscount=GetTTFLabel(getlocal("recharge_discount",{tmpStoreCfg["goldPreferential"][index]}),G_textSize)
                    buyGemsDiscount:setAnchorPoint(ccp(1,1))
                    buyGemsDiscount:setPosition(ccp(disParent:getContentSize().width-5,disParent:getContentSize().height - 30))
                    buyGemsDiscount:setColor(G_ColorYellow)
                    if platCfg.platCfgStoreShowDisCount[G_curPlatName()]==nil then
                        disParent:addChild(buyGemsDiscount,1)
                    end
                end

                -------------------------金币显示方式不同---------------------------
               --[[if G_curPlatName()=="9010001" then

                    local str = tmpStoreCfg["gold"][index]
                    if index>5 then
                        str = tmpStoreCfg["gold"][index]
                    else
                        str = mPrice*10
                    end
                    
                    if index<=2 then
                        local buyGemsNum=GetBMLabel(str,G_GoldFontSrc2,22)
                        buyGemsNum:setAnchorPoint(ccp(1,0.5))
                        buyGemsNum:setPosition(ccp(vipRechargeSprie:getContentSize().width/2-2,70))
                        vipRechargeSprie:addChild(buyGemsNum,1)
                        buyGemsNum:setScale(0.8)

                        local buyGemsNum2=GetBMLabel("+"..tmpStoreCfg["gold"][index]-mPrice*10,G_GoldFontSrc2,22)
                        buyGemsNum2:setAnchorPoint(ccp(0,0.5))
                        buyGemsNum2:setPosition(ccp(vipRechargeSprie:getContentSize().width/2+2,70))
                        buyGemsNum2:setScale(0.6)
                        vipRechargeSprie:addChild(buyGemsNum2,1)
                    else
                        local buyGemsNum=GetBMLabel(str,G_GoldFontSrc2,22)
                        buyGemsNum:setAnchorPoint(ccp(0.5,0.5))
                        buyGemsNum:setPosition(ccp(vipRechargeSprie:getContentSize().width/2,70))
                        vipRechargeSprie:addChild(buyGemsNum,1)
                        buyGemsNum:setScale(0.8)

                    end

                else
                        --]]
                    local buyGemsNum=GetBMLabel(tmpStoreCfg["gold"][index],G_GoldFontSrc2,22)
                    buyGemsNum:setAnchorPoint(ccp(0.5,0.5))
                    buyGemsNum:setPosition(ccp(vipRechargeSprie:getContentSize().width/2, 100))
                   -- vipRechargeSprie:addChild(buyGemsNum,1)
                    --buyGemsNum:setScale(0.8)

                    local numpsr = self:setNumPicture(false, tmpStoreCfg["gold"][index], "recharge_", 26)
                    numpsr:setAnchorPoint(ccp(0.5,0.5))
                    local nodeWidth = string.len(tmpStoreCfg["gold"][index]) * 30 / 2
                    numpsr:setPosition(ccp(vipRechargeSprie:getContentSize().width/2 - nodeWidth, 70))
                    vipRechargeSprie:addChild(numpsr,1)

                    if base.isPay1Open==1 and playerVoApi:getPlayerLevel()>=70 and (G_curPlatName()=="0" or (G_curPlatName()=="9004001" and G_Version<=22)) then
                        local addGemsStr=""
                        local newtmpStoreCfg=platCfg.platCfgStoreCfg["9004037"]
                        local addGems=math.floor(((newtmpStoreCfg["gold"][index]-tmpStoreCfg["gold"][index])/tmpStoreCfg["gold"][index])*100)
                        print("addGems...",addGems)
                        addGemsStr="+"..addGems.."%"
                        local addGemsLb=GetTTFLabel(addGemsStr,G_textSize)
                        addGemsLb:setAnchorPoint(ccp(1,0.5))
                        addGemsLb:setPosition(ccp(vipRechargeSprie:getContentSize().width-10,70))
                        vipRechargeSprie:addChild(addGemsLb,1)
                        addGemsLb:setColor(G_ColorYellow)
                    end
                --end

                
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

function rechargeTabNew:doUserHandler()
	local function rechargeHandler(tag,object)
		if G_checkClickEnable()==false then
			do
				return
			end
		end
		PlayEffect(audioCfg.mouseClick)
		if tag==444 then
		  require "luascript/script/game/scene/gamedialog/vipDialog/otherRechargeDialog"
	      local vd1 = otherRechargeDialog:new()
	      local vd = vd1:init("panelBg.png",true,CCSizeMake(768,800),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),{},nil,nil,"Пополнение",true,self.layerNum+1)
	      sceneGame:addChild(vd,self.layerNum+1)
		  do return end
		end
		local specialFlag
		if(tag==333)then
			specialFlag=1
		else
			specialFlag=0
		end
        local productid=nil
        if self.selectIndex==1 and (G_curPlatName()=="9002002" or G_curPlatName()=="0") then
            local httpUrl="http://"..base.serverIp.."/tank-server/public/index.php/api/stat/bindorder?"
            httpUrl=httpUrl.."zid="..base.curZoneID.."&act=4&uid="..playerVoApi:getUid()
            local retStr=G_sendHttpRequest(G_getIsMustHttps(httpUrl),"")
            if(retStr~="")then
                local retData=G_Json.decode(retStr)
                if(retData["ret"]==0 or retData["ret"]=="0")then
                    if retData["order"] and retData["order"]~="" then
                        productid=retData["order"]
                    end
                end
            end
        end
        if base.isPay1Open==1 and playerVoApi:getPlayerLevel()>=70 and (G_curPlatName()=="0" or (G_curPlatName()=="9004001" and G_Version<=22)) then
            local serverCode = "shipios"
            if base.curOldZoneID==nil or tostring(base.curOldZoneID)=="0" then
                serverCode = serverCode..base.curZoneID
            else
                serverCode = serverCode..base.curOldZoneID
            end
            local thirdPayUrl=platCfg.platCfgThirdPayRechargeUrl[G_curPlatName()].."?passport="..tostring(base.platformUserId).."&serverCode="..serverCode.."&roleid="..tostring(playerVoApi:getUid()).."&time="..tostring(base.serverTime)
            local tmpTb={}
            tmpTb["action"]="openUrl"
            tmpTb["parms"]={}
            tmpTb["parms"]["url"]=G_getIsMustHttps(thirdPayUrl)
            local cjson=G_Json.encode(tmpTb)
            G_accessCPlusFunction(cjson)
        else
            vipVoApi:gotoRecharge(self.selectIndex,self.layerNum,specialFlag,productid)
        end
	end
    self.rechargeBtn = GetButtonItem("newBtnRecharge.png","newBtnRecharge_Down.png","newBtnRecharge_Down.png",rechargeHandler,nil,getlocal("recharge"),G_t10);
	local rechargeBtnMenu = CCMenu:createWithItem(self.rechargeBtn)
	rechargeBtnMenu:setTouchPriority(-(self.layerNum-1)*20-4)

	local rechargeBtnY = 60
	if G_curPlatName()=="efunandroidtw" or G_curPlatName()=="efunandroidnm" then --efun版
		rechargeBtnMenu:setPosition(ccp(self.bgLayer:getContentSize().width/4,rechargeBtnY))
		local function turnToOfficalHandler()
			local tmpTb={}
			tmpTb["action"]="toOfficalWebSite"
			tmpTb["parms"]={}
			tmpTb["parms"]["username"]=playerVoApi:getPlayerName()
			tmpTb["parms"]["uselv"]=playerVoApi:getPlayerLevel()
			tmpTb["parms"]["zoneid"]=tonumber(base.curZoneID)
			tmpTb["parms"]["gameid"]=playerVoApi:getUid()
			tmpTb["parms"]["svrname"]=base.curZoneServerName
			local cjson=G_Json.encode(tmpTb)
			G_accessCPlusFunction(cjson)
		end
		local turnToOfficalBtn=GetButtonItem("newBtnRecharge.png","newBtnRecharge_Down.png","newBtnRecharge_Down.png",turnToOfficalHandler,nil,getlocal("turnToOffical"),28);

		local turnToOfficalBtnMenu=CCMenu:createWithItem(turnToOfficalBtn)
		turnToOfficalBtnMenu:setTouchPriority(-(self.layerNum-1)*20-4)
		turnToOfficalBtnMenu:setPosition(ccp(self.bgLayer:getContentSize().width*3/4,rechargeBtnY))
		self.bgLayer:addChild(turnToOfficalBtnMenu)
	else
		rechargeBtnMenu:setPosition(ccp(self.bgLayer:getContentSize().width/2,rechargeBtnY))
	end
	if  (G_curPlatName()=="9009001") then --俄罗斯安卓
        if base.isPay1Open and base.isPay1Open==1 then
            rechargeBtnMenu:setPosition(ccp(self.bgLayer:getContentSize().width/4,rechargeBtnY))
            local thirdRechargeBtn=GetButtonItem("newBtnRecharge.png","newBtnRecharge_Down.png","newBtnRecharge_Down.png",rechargeHandler,333,getlocal("otherMethodForRecharge"),28)
            local thirdRechargeBtnMenu=CCMenu:createWithItem(thirdRechargeBtn)
            thirdRechargeBtnMenu:setTouchPriority(-(self.layerNum-1)*20-4)
            thirdRechargeBtnMenu:setPosition(ccp(self.bgLayer:getContentSize().width*3/4,rechargeBtnY))
            self.bgLayer:addChild(thirdRechargeBtnMenu)
        end
    elseif G_curPlatName()=="9009002" or G_curPlatName()=="9009005" then
        if base.isAndroidPay and base.isAndroidPay==1 and playerVoApi:getPlayerLevel()>=10 then
            rechargeBtnMenu:setPosition(ccp(self.bgLayer:getContentSize().width/4,rechargeBtnY))
            local thirdRechargeBtn=GetButtonItem("BigBtnBlue.png","BigBtnBlue_Down.png","BigBtnBlue_Down.png",rechargeHandler,333,getlocal("otherMethodForRecharge"),28)
            local thirdRechargeBtnMenu=CCMenu:createWithItem(thirdRechargeBtn)
            thirdRechargeBtnMenu:setTouchPriority(-(self.layerNum-1)*20-4)
            thirdRechargeBtnMenu:setPosition(ccp(self.bgLayer:getContentSize().width*3/4,rechargeBtnY))
            self.bgLayer:addChild(thirdRechargeBtnMenu,5)
        
        elseif base.isAndroidPay and base.isAndroidPay==2 and playerVoApi:getPlayerLevel()>=10 then
            if self.rechargeBtn and rechargeBtnMenu then
                self.rechargeBtn:removeFromParentAndCleanup(true)
                self.rechargeBtn=nil
                
                --rechargeBtnMenu::removeFromParentAndCleanup(true)
                --rechargeBtnMenu=nil
            end
            self.rechargeBtn = GetButtonItem("BtnRechargeSmall.png","BtnRechargeSmall_Down.png","BtnRechargeSmall_Down.png",rechargeHandler,nil,getlocal("recharge"),28);
            rechargeBtnMenu = CCMenu:createWithItem(self.rechargeBtn)
            rechargeBtnMenu:setTouchPriority(-(self.layerNum-1)*20-4)
            rechargeBtnMenu:setPosition(ccp(self.bgLayer:getContentSize().width/2,rechargeBtnY))
        local thirdRechargeBtn=GetButtonItem("BtnOkSmall.png","BtnOkSmall_Down.png","BtnOkSmall_Down.png",rechargeHandler,333,"Другие",28)
            --thirdRechargeBtn:setScaleX(btnScale)
            local thirdRechargeBtnMenu=CCMenu:createWithItem(thirdRechargeBtn)
            thirdRechargeBtnMenu:setTouchPriority(-(self.layerNum-1)*20-4)
            thirdRechargeBtnMenu:setPosition(ccp(self.bgLayer:getContentSize().width*3/4+50,rechargeBtnY))
            self.bgLayer:addChild(thirdRechargeBtnMenu,5)
            
            
            local otherthirdRechargeBtn=GetButtonItem("BtnOkSmall.png","BtnOkSmall_Down.png","BtnOkSmall_Down.png",rechargeHandler,444,"CMC",28)
           -- otherthirdRechargeBtn:setScaleX(btnScale)
            local otherthirdRechargeBtnMenu=CCMenu:createWithItem(otherthirdRechargeBtn)
            otherthirdRechargeBtnMenu:setTouchPriority(-(self.layerNum-1)*20-4)
            otherthirdRechargeBtnMenu:setPosition(ccp(self.bgLayer:getContentSize().width*1/4-50,rechargeBtnY))
            self.bgLayer:addChild(otherthirdRechargeBtnMenu,5)
        
        end
    elseif base.thirdPay and base.thirdPay==1 and platCfg.platCfgThirdPayRechargeUrl[G_curPlatName()] and G_isShowThirdPayBtn()==true then

        local function showThirdPay(ispaypal)
            ispaypal=ispaypal==1 and 1 or 0
             require "luascript/script/game/scene/gamedialog/vipDialogNew/rechargeMovgaThirdpay"
             local vrd = rechargeMovgaThirdpay:new(ispaypal)
             local vd = vrd:init("panelBg.png",true,CCSizeMake(600,1000),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),nil,nil,nil,getlocal("buyGemsTiTle"),true,self.layerNum+1)
             sceneGame:addChild(vd,self.layerNum+1)

            -- local thirdPayUrl=platCfg.platCfgThirdPayRechargeUrl[G_curPlatName()].."?game_server_id="..tostring(base.curZoneID).."&game_user_id="..tostring(playerVoApi:getUid()).."&game_user_name="..tostring(playerVoApi:getPlayerName()).."&mobile=1"
            -- local tmpTb={}
            -- tmpTb["action"]="openUrl"
            -- tmpTb["parms"]={}
            -- tmpTb["parms"]["url"]=G_getIsMustHttps(thirdPayUrl)
            -- local cjson=G_Json.encode(tmpTb)
            -- G_accessCPlusFunction(cjson)
        end

        if G_isGermony()==true then

            CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
            CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
            CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("public/acAllianceshare.plist")
            CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
            CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)

            rechargeBtnMenu:setPosition(ccp(self.bgLayer:getContentSize().width/4-10,rechargeBtnY))
            G_addBtn(self.bgLayer, self.layerNum, ccp(290,rechargeBtnY), getlocal("third_recharge_btn_lb1"), "allianceshare_green.png", "allianceshare_green.png", showThirdPay, {scale=1.1, fsize=18, tag=1, touchNum=5})
            G_addBtn(self.bgLayer, self.layerNum, ccp(450,rechargeBtnY), getlocal("recharge_moreOffer"), "allianceshare_green.png", "allianceshare_green.png", showThirdPay, {scale=1.1, fsize=18, touchNum=5})

        else
            rechargeBtnMenu:setPosition(ccp(self.bgLayer:getContentSize().width/4,rechargeBtnY))
            local thirdRechargeBtn=GetButtonItem("BigRechargeGreen.png","BigRechargeGreen_Down.png","BigRechargeGreen_Down.png",showThirdPay,333,getlocal("recharge_moreOffer"),28)
            local thirdRechargeBtnMenu=CCMenu:createWithItem(thirdRechargeBtn)
            thirdRechargeBtnMenu:setTouchPriority(-(self.layerNum-1)*20-4)
            thirdRechargeBtnMenu:setPosition(ccp(self.bgLayer:getContentSize().width*3/4,rechargeBtnY))
            self.bgLayer:addChild(thirdRechargeBtnMenu,5)
        end
	end


    local menuBg = CCSprite:createWithSpriteFrameName("rechargeBtnBg.png")
    menuBg:setScaleX((self.bgLayer:getContentSize().width - 21)/menuBg:getContentSize().width)
    menuBg:setScaleY((120-25)/menuBg:getContentSize().height)
    menuBg:setAnchorPoint(ccp(0.5,0.5))
    menuBg:setPosition(self.bgLayer:getContentSize().width/2,25+(120-25)/2)
    self.bgLayer:addChild(menuBg)

    local bgLine = CCSprite:createWithSpriteFrameName("report_line.png")
    bgLine:setScaleX((self.bgLayer:getContentSize().width - 20)/bgLine:getContentSize().width)
    bgLine:setPosition(self.bgLayer:getContentSize().width/2,120)
    self.bgLayer:addChild(bgLine)
    if G_curPlatName()=="9011005" then
        local descLb=GetTTFLabelWrap("네이버 앱스토어를 설치해주세요",25,CCSizeMake(self.bgLayer:getContentSize().width-40,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
        descLb:setPosition(self.bgLayer:getContentSize().width/2,100)
        self.bgLayer:addChild(descLb)
        rechargeBtnMenu:setPosition(self.bgLayer:getContentSize().width/2,40)
    end

    self.bgLayer:addChild(rechargeBtnMenu)

	self:tick()
end

function rechargeTabNew:tick()  
    local firstRechargeVo = activityVoApi:getActivityVo("firstRecharge")
    if firstRechargeVo ~= nil and activityVoApi:isStart(firstRechargeVo) == true then
        local buygems=playerVoApi:getBuygems()
        if buygems==0 and self.isFirstRecharge==false then
            if self.tv~=nil then
                self.isFirstRecharge=true
                self.tv:reloadData()
            end
        elseif buygems>0 and self.isFirstRecharge==true then
            if self.tv~=nil then
                self.isFirstRecharge=false
                self.tv:reloadData()
            end
        end
    end
end
function rechargeTabNew:isShowOtherRecharge()
    if (G_curPlatName()=="0" or G_curPlatName()=="9014002"  or G_curPlatName()=="9014005") and base.isAndroidPay and base.isAndroidPay>0 and playerVoApi:getPlayerLevel()>=10 then
        return true
    end
    return false
end
--添加数字图片
function rechargeTabNew:setNumPicture(haveX, num, pictureName, picturelen)
    local numNode = CCNode:create()
    local len = string.len(num)
    local total = tonumber(num)
    if haveX == true then
        beginNum = CCSprite:createWithSpriteFrameName("recharge_1_x.png")
        numNode:addChild(beginNum)
        beginNum:setScale(0.8)
        for i = 1,  len do
            local lastNum = math.floor(total / math.pow(10, len - i))
            total = total % math.pow(10, len - i)
            local numspr  = CCSprite:createWithSpriteFrameName(pictureName..lastNum..".png")
            numNode:addChild(numspr)
            numspr:setPositionX(picturelen * i)
        end
    else
        for i = 1, len do
            local lastNum = math.floor(total / math.pow(10, len - i))
            total = total % math.pow(10, len - i)
            local numspr  = CCSprite:createWithSpriteFrameName(pictureName..lastNum..".png")
            numNode:addChild(numspr)
            numspr:setPositionX(picturelen * i)
        end
    end
    return numNode
end

function rechargeTabNew:refreshFirstIcon()
    local function requestCallBack()
        if self and self.bgLayer and tolua.cast(self.bgLayer, "CCLayer") ~= nil then
            if self.tv then
                self.tv:reloadData()
            end
        end
    end
    acScfbVoApi:refreshFirstchar(requestCallBack)
end

function rechargeTabNew:dispose()
    eventDispatcher:removeEventListener("recharge_first_refresh", self.refreshFirst)
	self.parent=nil
	self.bgLayer=nil
	self.firstRechargeLabel=nil
	self.tv=nil
	self.layerNum=nil
	self.gems=nil
	self.selectIndex=nil
    self.lastSelectIndex = nil
	self.rechargeBtn=nil
	self.isFirstRecharge=nil
    self.topforbidSp=nil
	self.bottomforbidSp=nil --底部遮挡层
	self.monthCardOpen=nil
    self.refreshFirst = nil 
	self=nil
end
