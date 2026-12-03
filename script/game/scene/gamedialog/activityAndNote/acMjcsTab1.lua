acMjcsTab1={
}

function acMjcsTab1:new(layerNum)
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    self.layerNum=layerNum
    -- self.state = 0 

    return nc;
end

function acMjcsTab1:init(parent)
	self.bgLayer=CCLayer:create()
    self.parent=parent

	-- banner
	local sy = G_SH - 160
	local vo = acMjcsVoApi:getAcVo()
	local bannerStr = "public/acMjcs/ac_mjcs_bannerBkg.jpg"
	if vo.version > 1 then
		if vo.version == 5 then
			bannerStr = "public/acMjcs/ac_mjcs_bannerBkg_v4.jpg"
		elseif vo.version >= 7 and vo.version <= 9 then
			bannerStr = "public/acMjcs/ac_mjcs_bannerBkg_v6.jpg"
		elseif vo.version >= 10 and vo.version <= 33 then
			bannerStr = "public/acMjcs/ac_mjcs_bannerBkg_v7.jpg"
		else
			bannerStr = "public/acMjcs/ac_mjcs_bannerBkg_v"..vo.version..".jpg"
		end
		
	end
    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
	local bkg = G_addSp_noPlist(self.bgLayer, bannerStr, ccp(G_VisibleSizeWidth*0.5,sy + 5), {anchorCcp=ccp(0.5,1), childNum=1, touchNum=4, layerNum=self.layerNum})
	CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)

	local bkgW=bkg:getContentSize().width
    local bkgH=bkg:getContentSize().height

	if vo.version and vo.version >= 4 then
		G_addSp(bkg, ccp(150, 0), "ac_mjcs_hero_1_v"..vo.version..".png", {anchorCcp=ccp(0.5, 0)})
	end

	local node = CCNode:create()
	node:setContentSize(CCSizeMake(G_VisibleSizeWidth,G_VisibleSizeWidth*(390/640)))
	node:setAnchorPoint(ccp(0.5,1))
	node:setPosition(ccp(G_VisibleSizeWidth/2,G_VisibleSizeHeight-160))
	self.bgLayer:addChild(node,2)

	-- 活动时间
 	-- local acTimeLb=GetTTFLabel(acMjcsVoApi:getTimeStr(),22,true)
	-- acTimeLb:setPosition(ccp(G_VisibleSizeWidth/2,G_VisibleSizeHeight-185))
	-- acTimeLb:setColor(G_ColorYellowPro)
	-- self.bgLayer:addChild(acTimeLb)
	-- self.acTimeLb=acTimeLb
	local fontSize = G_getLS(20, 18)
	local timeStrLb = G_addWrapLb(bkg, ccp(bkgW/4*3, bkgH-10), getlocal("activity_timeLabel"), fontSize, bkgW/2, {anchorCcp=ccp(0.5, 1), lbType="center"})
    G_addWrapLb(bkg, ccp(timeStrLb:getPositionX(), timeStrLb:getPositionY() - G_getH(timeStrLb) - 5), acMjcsVoApi:getTimeStr(), fontSize, G_VisibleSizeWidth/2, {anchorCcp=ccp(0.5, 1), lbType="center"})

	-- i
	local payRewardList,diamond,count = acMjcsVoApi:payRewardList()
	local loginDay = acMjcsVoApi:loginDay()
	G_addInfoBtn(bkg, self.layerNum, ccp(bkgW - 10, timeStrLb:getPositionY() - G_getH(timeStrLb)), 4, "activity_mjcs_tab1_info", {childNum=5, anchorCcp=ccp(1, 0.5), paramTb={{}, {(acMjcsVoApi:loginReward(loginDay))[1].name}, {diamond,payRewardList[1].name,count}}})


	-- 放大按钮
	local function left()
		if G_checkClickEnable()==false then
            do return end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
		PlayEffect(audioCfg.mouseClick)
		if vo.tab2Version == 2 then
			-- 将领信息弹板
			local heroId = vo.acCfg.heroId[1]
            require "luascript/script/game/scene/gamedialog/activityAndNote/acHuoxianmingjiangHeroInfoDialog"
            local td = acHuoxianmingjiangHeroInfoDialog:new(heroId, 6)
            local dialog = td:init("PanelHeaderPopup.png",self.layerNum+1,CCRect(168, 86, 10, 10),CCSizeMake(600,800),getlocal("report_hero_message"))
            sceneGame:addChild(dialog,self.layerNum+1)
		else
			local adjutantId = vo.acCfg.heroId[1]
			-- 副关信息弹板
			heroAdjutantVoApi:showInfoSmallDialog(self.layerNum+1, {adjutantId,nil,nil,nil,nil,nil,true})
		end
    end
	
	local searchBtn = G_addBtn(bkg, self.layerNum, ccp(10, bkgH*0.5), "", "ac_mjcs_searchBtn.png", "ac_mjcs_searchBtn.png", left, {anchorCcp=ccp(0,0.5), touchNum=5})

    self:initUp()

    -- 分割金属条
    local metalPartitionBar = CCSprite:createWithSpriteFrameName("acLuckyCard2018_title_line.png")
    metalPartitionBar:setAnchorPoint(ccp(0.5,0))
    metalPartitionBar:setPosition(ccp(G_VisibleSizeWidth/2,G_VisibleSizeHeight-480))
    self.bgLayer:addChild(metalPartitionBar, 2)
	if vo.version == 6 then
		searchBtn:setPositionY(searchBtn:getPositionY() - 110)
		metalPartitionBar:setOpacity(0)
	end
    -- TableView
    self.cellNum = math.ceil(acMjcsVoApi:shopSellNum()/3)
	self.cellHeight = 251
	self.tvWidth = G_VisibleSizeWidth - 60
	self.tvHeight = metalPartitionBar:getPositionY() - metalPartitionBar:getContentSize().height -30
	local function callBack(...)
		return self:eventHandler(...)
	end
	local hd= LuaEventHandler:createHandler(callBack)
	local pos = ccp(30,20)
    self.tv=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(self.tvWidth,self.tvHeight),nil)
    self.tv:setTableViewTouchPriority(-(self.layerNum-1)*20-3)
    self.tv:setPosition(pos)
    self.bgLayer:addChild(self.tv)

    --以下代码处理上下遮挡层
    local function forbidClick()
    end
    local capInSet = CCRect(20, 20, 10, 10);
    self.topforbidSp=LuaCCScale9Sprite:createWithSpriteFrameName("panelItemBg.png",capInSet,forbidClick)
    self.topforbidSp:setTouchPriority(-(self.layerNum-1)*20-4)
    self.topforbidSp:setAnchorPoint(ccp(0,0))
    local topY
    local topHeight
    if(self.tv~=nil)then
        local tvX,tvY=self.tv:getPosition()
        topY=tvY+self.tv:getViewSize().height
        topHeight=G_VisibleSizeHeight-topY
    else
        topHeight=0
        topY=0
    end
    self.topforbidSp:setContentSize(CCSize(G_VisibleSizeWidth,topHeight-160))
    self.topforbidSp:setPosition(0,topY)
    self.bgLayer:addChild(self.topforbidSp)

    self:resetForbidLayer()
    self.topforbidSp:setVisible(false)

	return self.bgLayer
end

function acMjcsTab1:resetForbidLayer()
	if(self.tv~=nil)then

	else
		if self.topforbidSp then
        	self.topforbidSp:setPosition(ccp(9999,0))
    	end
   end
end

function acMjcsTab1:eventHandler(handler,fn,idx,cel)
    if fn=="numberOfCellsInTableView" then
	    return self.cellNum
    elseif fn=="tableCellSizeForIndex" then
        return CCSizeMake(self.tvWidth,self.cellHeight)
    elseif fn=="tableCellAtIndex" then
        local cell=CCTableViewCell:new()
        cell:autorelease()
		local vo = acMjcsVoApi:getAcVo()

		for i=1,3 do
			local thisNum = idx*3+i
			if vo.acCfg.shop[thisNum] == nil then
				break
			end
			--奖励的单个列表
			--前两个背景图不一样
			local tbBgName = ""
			local btnStr, btnStr1 = "", ""
	        if idx==0 and i<3 then
				tbBgName = "ac_mjcs_itemFrame_yellow.png"
				btnStr, btnStr1 = "newUI_btn4.png", "newUI_btn4.png"
			else
				tbBgName = "vipshop2_cellBg.png"
				btnStr, btnStr1 = "newUI_btn6.png", "newUI_btn6.png"
			end
			local tbBg = CCSprite:createWithSpriteFrameName(tbBgName)
			--取余（列），确定每个元素位置
			local remainder = i%3
			local bgHeight = self.cellHeight-10
			if remainder==1 then
				tbBg:setAnchorPoint(ccp(0,1))
				tbBg:setPosition(ccp(0,self.cellHeight))
			elseif remainder==2 then
				tbBg:setAnchorPoint(ccp(0.5,1))
				tbBg:setPosition(ccp(self.tvWidth/2,self.cellHeight))
			else
				tbBg:setAnchorPoint(ccp(1,1))
				tbBg:setPosition(ccp(self.tvWidth,self.cellHeight))
			end
			cell:addChild(tbBg)
			local tbBgWidth = G_getW(tbBg)
			local fontSize = G_getLS(20, 16)

		    --购买限制
			local fontColor1
			
			if acMjcsVoApi:shopIsNotFinish(thisNum) then
				fontColor1 = G_ColorWhite
			else
				fontColor1 = G_ColorRed
			end
			local title = G_addWrapLb(tbBg, ccp(tbBgWidth/2, G_getH(tbBg) - 10), acMjcsVoApi:limitedPurchaseQuantityDes(thisNum), fontSize, G_getW(tbBg) - 10, {fColor=fontColor1,anchorCcp=ccp(0.5, 1), lbType="center",childNum=3})
			local titleBgSp = G_addSp(tbBg, ccp(G_getPx(title), G_getPy(title)-G_getH(title)/2), "newUI_label_blackBg.png", {anchorCcp=ccp(0.5, 0.5),noTouch=true,childNum=1})
			titleBgSp:setScaleX(160/250)

			local shopSellList,commodityCost,commodityCount = acMjcsVoApi:shopSell(thisNum)
	    	local function showTip()
				propInfoDialog:create(sceneGame,shopSellList[1],self.layerNum+3,nil,nil,nil,nil,nil,nil,true)
				return false
			end
			
			local iconSp, scale = G_getItemIcon(shopSellList[1], 100, true, self.layerNum + 1, showTip)
            iconSp:setAnchorPoint(ccp(0.5,1))
            iconSp:setPosition(ccp(tbBgWidth/2, title:getPositionY() - G_getH(title) - 5))
            iconSp:setTouchPriority(-(self.layerNum-1)*20-2)
			tbBg:addChild(iconSp)
			if shopSellList[1].type=="p" then
				G_showPropDetail2(shopSellList[1].key,iconSp,nil,nil,self.layerNum,nil,-326)
			end

            local numLb=GetTTFLabel("x"..FormatNumber(shopSellList[1].num),20/scale)
            numLb:setAnchorPoint(ccp(1,0))
            numLb:setPosition(ccp(iconSp:getContentSize().width - 10,5))
			iconSp:addChild(numLb,4)
			
            -- local numBg=LuaCCScale9Sprite:createWithSpriteFrameName("BlackBg.png",CCRect(2,2,2,2),function ()end)
            -- numBg:setAnchorPoint(ccp(1,0))
            -- numBg:setContentSize(CCSizeMake(numLb:getContentSize().width*numLb:getScale()+5,numLb:getContentSize().height*numLb:getScale()-2))
            -- numBg:setPosition(ccp(iconSp:getContentSize().width-10,5))
            -- numBg:setOpacity(150)
			-- iconSp:addChild(numBg,3)
			
			-- 钻石图标
			local goldIcon = CCSprite:createWithSpriteFrameName("IconGold.png")
			goldIcon:setAnchorPoint(ccp(0.5, 1))
			goldIcon:setPosition(ccp(tbBg:getContentSize().width/2-15,98))
			tbBg:addChild(goldIcon)

			-- 钻石数量
            local costDes = GetTTFLabel(commodityCost,22)
            costDes:setAnchorPoint(ccp(0, 1))
			costDes:setPosition(ccp(goldIcon:getPositionX()+goldIcon:getContentSize().width/2+2,95))
			tbBg:addChild(costDes)
			
            if playerVoApi:getGems() >= commodityCost then
		    	costDes:setColor(G_ColorGreenNew)
			else
				costDes:setColor(G_ColorRed)
			end

			local purchaseNum=acMjcsVoApi:purchaseQuantity(thisNum)

			local function secondConfirm(num )
				local shopNum = num
				local function secondTipFunc(sbFlag)
					local keyName = "active.mjcs"
	                local sValue=base.serverTime .. "_" .. sbFlag
	                G_changePopFlag(keyName,sValue)
	                
	            end

	            local function confirmHandler( num )
	            	if self.tv:getScrollEnable()==true and self.tv:getIsScrolled()==false then
						local function refreshFunc(reward)
							playerVoApi:setGems(playerVoApi:getGems()-commodityCost*shopNum)
		                    local recordPoint = self.tv:getRecordPoint()
		                    self.tv:reloadData()
							self.tv:recoverToRecordPoint(recordPoint)
							
							-- 红点刷新
							self.parent:setIconTipVisibleByIdx(acMjcsVoApi:tab2Reward(),2)

		                    -- 此处加弹板
		                    if reward then
		                        G_showRewardTip(reward, true)
							end
							
		                end
		                -- 兑换逻辑
		                acMjcsVoApi:socketMjcsBuy(refreshFunc,thisNum,shopNum)
            		end
	            end
	            local keyName = "active.mjcs"
	            if G_isPopBoard(keyName) then
                	-- G_showSecondConfirm(self.layerNum+1,true,true,getlocal("dialog_title_prompt"),getlocal("championshipWar_second_tip_des",{num*commodityCost}),true,confirmHandler,secondTipFunc)
					G_showSecondConfirmNew(self.layerNum+1,getlocal("dialog_title_prompt"),getlocal("championshipWar_second_tip_des",{num*commodityCost}),true,confirmHandler,secondTipFunc,function ()end)
					do return end
				else
					confirmHandler(num)
				end
			end

			local function showBuyDialog()
        		if playerVoApi:getGems() < commodityCost then
					GemsNotEnoughDialog(nil,nil,commodityCost-playerVoApi:getGems(),self.layerNum+1,commodityCost)
				else
					-- 批量购买弹板 
					local costTb = {}
					costTb["gem"] = commodityCost
					-- smallDialog:showBuyPropsDialog("TankInforPanel.png",CCSizeMake(550,500),CCRect(0, 0, 400, 350),CCRect(130, 50, 1, 1),true,self.layerNum+1,shopSellList[1],costTb,secondConfirm,commodityCount-purchaseNum,nil,getlocal("buy"))
					-- smallDialog:showBuyPropsDialogWithSlider(self.layerNum+1,shopSellList[1],costTb,secondConfirm,commodityCount-purchaseNum)

					local params = {}
				    params.layerNum = self.layerNum + 1
				    params.titleStr = ""
				    params.width = 540
				    params.height = 500
				    params.jpgBg = true

				    params.dataTb = {} -- newSmall的特殊处理参数
				    params.dataTb.selectCallBack = secondConfirm
				    params.dataTb.item = shopSellList[1]
				    params.dataTb.btn = { pic = "newUI_btn5.png", str = getlocal("buy")}
				    params.dataTb.selectMax = commodityCount-purchaseNum
				    params.dataTb.selectMin = 1
				    params.dataTb.costItem = { pic = "IconGold.png", num = commodityCost}
				    G_showSelectNumNewSD(params)
        		end
            end
			local lotteryBtn=GetButtonItem(btnStr,btnStr1,btnStr1,showBuyDialog,nil,getlocal("buy"),fontSize,11)
		    local lotteryMenu=CCMenu:createWithItem(lotteryBtn)
		    lotteryMenu:setTouchPriority(-(self.layerNum-1)*20-2)
		    lotteryMenu:setAnchorPoint(ccp(0.5,1))
		    lotteryMenu:setPosition(ccp(tbBg:getContentSize().width/2,35))
		    tbBg:addChild(lotteryMenu)

			lotteryBtn:setScale(0.9)
		    lotteryBtn:setEnabled(acMjcsVoApi:shopIsNotFinish(thisNum))

			local lb=tolua.cast(lotteryBtn:getChildByTag(11),"CCLabelTTF")
			if(lb)then
				lb:setScale(1/0.9)
			end

		end
     	return cell
    end
end

function acMjcsTab1:initUp()
	if self.node then
		self.node:removeFromParentAndCleanup(true)
		self.node=nil
	end
	self.node = CCNode:create()
	self.node:setContentSize(CCSizeMake(G_VisibleSizeWidth, 320))
	self.node:setAnchorPoint(ccp(0.5,1))
	self.node:setPosition(ccp(G_VisibleSizeWidth/2,G_VisibleSizeHeight-160))
	self.bgLayer:addChild(self.node, 2)

	local payRewardList,diamond,count = acMjcsVoApi:payRewardList()
	local receiptsNum,surplusNum = acMjcsVoApi:payRewardNum()
    local fontSize = G_getLS(18, 16)
	-- 充值任务
	local vo = acMjcsVoApi:getAcVo()
	-- 底框
	local taskbgstr = "ac_mjcs_topFrame_yellow.png"
	if vo.version == 6 or vo.version == 10 or vo.version == 11 then
		taskbgstr = "ac_mjcs_topFrame_yellow_v6.png"
	end
	local leftTaskBkg = G_addSp(self.node, ccp(G_SW/2, 140), taskbgstr, {anchorCcp=ccp(0, 0.5)})
	-- 任务标题
	local leftTopLb1 = G_addWrapLb(leftTaskBkg, ccp(G_getW(leftTaskBkg)/2, G_getH(leftTaskBkg) - 3), getlocal("activity_mjcs_task_lb1", {diamond}), G_getLS(18, 14), G_getW(leftTaskBkg), {fColor=G_ColorWhite,anchorCcp=ccp(0.5, 1), lbType="center"})
	local leftTopLb2 = G_addWrapLb(leftTaskBkg, ccp(G_getW(leftTaskBkg)/2, leftTopLb1:getPositionY() - G_getH(leftTopLb1) - 2), getlocal("activity_mjcs_task_lb2", {surplusNum, count}), G_getLS(18, 14), G_getW(leftTaskBkg), {fColor=G_ColorWhite,anchorCcp=ccp(0.5, 1), lbType="center"})
	-- 奖励图标
	local heroIcon1, scale
	for i,v in ipairs(payRewardList) do
		local function iconTouch()
			propInfoDialog:create(sceneGame,v,self.layerNum+3,nil,nil,nil,nil,nil,nil,true)
			return false
		end    
		heroIcon1,scale = G_getItemIcon(v,G_getLS(100,90),true,self.layerNum + 1, iconTouch)
		heroIcon1:setTouchPriority(-(self.layerNum-1)*20-5)
		heroIcon1:setAnchorPoint(ccp(0.5, 1))
		heroIcon1:setPosition(ccp(G_getW(leftTaskBkg)/2, G_getH(leftTaskBkg) - G_getLS(50,60)))
		leftTaskBkg:addChild(heroIcon1)

		local numLabel = GetTTFLabel("x"..FormatNumber(v.num), 20 / scale)
		numLabel:setAnchorPoint(ccp(1, 0))
		numLabel:setPosition(G_getW(heroIcon1) - 10, 5)
		heroIcon1:addChild(numLabel, 1)
    end
    
	local canReceiveNum = acMjcsVoApi:canReceiveNum()
	local function lotteryHandler1( ... )
        PlayEffect(audioCfg.mouseClick)
        if G_checkClickEnable()==false then
            do
                return
            end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end

        local function refreshFunc(reward)
			self:initUp()
			self.parent:setIconTipVisibleByIdx(acMjcsVoApi:tab1Reward(),1)
			G_dadian2("ac_mjcs_reward_2", canReceiveNum) -- 充值打点
			-- 此处加弹板
			if reward then
				G_showRewardTip(reward, true)
			end
        end
        -- 兑换逻辑
        local judge = acMjcsVoApi:ifCanReceive()
        if judge==2 then
            local type = 2
            local index = 0
			acMjcsVoApi:socketMjcsTask(type, refreshFunc, index)
			
        elseif judge==0 then
			-- smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("activity_mjcs_alert"),30)
			vipVoApi:showRechargeDialog(self.layerNum+1)
			do return end
        end
	end
	local btnFontSize = G_getLS(28, 26)
	local judge = acMjcsVoApi:ifCanReceive()
	local btnStr = getlocal("daily_scene_get")
	if judge == 0 then
		btnStr = getlocal("recharge")
	end
	local lotteryBtn1str = "ac_mjcs_yellow_btn.png"
	if vo.version == 6 or vo.version == 10 or vo.version == 11 then
		btnFontSize = G_getLS(24, 22)
		lotteryBtn1str = "ac_mjcs_yellow_btn_v6.png"
	end
	local lotteryBtn1=GetButtonItem(lotteryBtn1str,lotteryBtn1str,lotteryBtn1str,lotteryHandler1,nil,btnStr,btnFontSize,11)
	lotteryBtn1:setAnchorPoint(ccp(0.5, 0))
	if vo.version ~= 6 and vo.version ~= 10 and vo.version ~= 11 then
		lotteryBtn1:setScale(0.7)
	end
	

	local lotteryMenu1=CCMenu:createWithItem(lotteryBtn1)
    lotteryMenu1:setTouchPriority(-(self.layerNum-1)*20-5)
    lotteryMenu1:setAnchorPoint(ccp(0.5, 0))
    lotteryMenu1:setPosition(ccp(G_getW(leftTaskBkg)/2, 2))
    leftTaskBkg:addChild(lotteryMenu1)

    local hasReward1 = GetTTFLabel(getlocal("backstage30005"),fontSize)
    hasReward1:setAnchorPoint(ccp(0.5, 0.5))
    hasReward1:setPosition(ccp(G_getW(leftTaskBkg)/2, 30))
    hasReward1:setColor(ccc3(168,168,168))
    leftTaskBkg:addChild(hasReward1)

    if acMjcsVoApi:ifCanReceive( )==0 then
    	hasReward1:setVisible(false)
    elseif acMjcsVoApi:ifCanReceive( )==2 then
        hasReward1:setVisible(false)
        G_addNumTip(lotteryBtn1,ccp(lotteryBtn1:getContentSize().width-2,lotteryBtn1:getContentSize().height-2),true,canReceiveNum,0.9)
    else 
        lotteryMenu1:setVisible(false)
	end
	
	-- 右边登录任务
	local realloginDay=acMjcsVoApi:loginDay()
	local loginReward=acMjcsVoApi:loginReward(realloginDay)
	if acMjcsVoApi:ifTomorrowLoginReward() then
		if acMjcsVoApi:ifLoginTodayReward() then
		else
			realloginDay=acMjcsVoApi:loginDay()+1
			loginReward=acMjcsVoApi:loginReward(realloginDay)
		end
   end

	-- 底框
	local taskbgstr2 = "ac_mjcs_topFrame_purple.png"
	if vo.version == 6 or vo.version == 10 or vo.version == 11 then
		taskbgstr2 = "ac_mjcs_topFrame_purple_v6.png"
	end
	local rightTaskBkg = G_addSp(self.node, ccp(G_SW/4*3, 140), taskbgstr2, {anchorCcp=ccp(0, 0.5)})
	-- 任务标题
	local rightTopLb = G_addWrapLb(rightTaskBkg, ccp(G_getW(rightTaskBkg)/2, G_getH(rightTaskBkg) - 3), getlocal("activity_mjcs_task_lb3", {realloginDay}), G_getLS(18, 14), G_getW(rightTaskBkg), {fColor=G_ColorWhite, anchorCcp=ccp(0.5, 1), lbType="center"})
	-- 奖励图标
	local heroIcon2, scale
	for i,v in ipairs(loginReward) do
		local function iconTouch()
			propInfoDialog:create(sceneGame,v,self.layerNum+3,nil,nil,nil,nil,nil,nil,true)
			return false
		end   
		heroIcon2,scale = G_getItemIcon(v,G_getLS(100,90),true,self.layerNum + 1, iconTouch)
		heroIcon2:setTouchPriority(-(self.layerNum-1)*20-5)
		heroIcon2:setAnchorPoint(ccp(0.5, 1))
		heroIcon2:setPosition(ccp(G_getW(rightTaskBkg)/2, G_getH(rightTaskBkg) - G_getLS(50,60)))
		rightTaskBkg:addChild(heroIcon2)
		
		local numLabel = GetTTFLabel("x"..FormatNumber(v.num), 20 / scale)
		numLabel:setAnchorPoint(ccp(1, 0))
		numLabel:setPosition(G_getW(heroIcon2) - 10, 5)
		heroIcon2:addChild(numLabel, 1)
    end

    local function lotteryHandler2( ... )
		PlayEffect(audioCfg.mouseClick)
        if G_checkClickEnable()==false then
            do
                return
            end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end

        local function refreshFunc(reward)
			self:initUp()
			self.parent:setIconTipVisibleByIdx(acMjcsVoApi:tab1Reward(),1)
			G_dadian2("ac_mjcs_reward_1", 1) -- 登录打点
			-- 此处加弹板
			if reward then
				G_showRewardTip(reward, true)
			end
        end
        -- 兑换逻辑
        if acMjcsVoApi:ifLoginTodayReward() then
            local type = 1
            local index = 0
            acMjcsVoApi:socketMjcsTask(type, refreshFunc, index)
        else
			smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("activity_mjcs_alert"),30)
			do return end
        end
	end
	local lotteryBtn2str = "ac_mjcs_green_btn.png"
	if vo.version == 6 or vo.version == 10 or vo.version == 11 then
		lotteryBtn2str = "ac_mjcs_green_btn_v6.png"
	end
	local lotteryBtn2=GetButtonItem(lotteryBtn2str,lotteryBtn2str,lotteryBtn2str,lotteryHandler2,nil,getlocal("daily_scene_get"),btnFontSize,11)
	lotteryBtn2:setAnchorPoint(ccp(0.5, 0))
	if vo.version ~= 6 and vo.version ~= 10 and vo.version ~= 11 then
		lotteryBtn2:setScale(0.7)
	end
	
	local lotteryMenu2=CCMenu:createWithItem(lotteryBtn2)
    lotteryMenu2:setTouchPriority(-(self.layerNum-1)*20-5)
    lotteryMenu2:setAnchorPoint(ccp(0.5, 0))
    lotteryMenu2:setPosition(ccp(G_getW(rightTaskBkg)/2, 2))
    rightTaskBkg:addChild(lotteryMenu2)

    local hasReward2 = GetTTFLabel(getlocal("backstage30005"),fontSize)
    hasReward2:setAnchorPoint(ccp(0.5, 0.5))
    hasReward2:setPosition(ccp(G_getW(rightTaskBkg)/2, 30))
    hasReward2:setColor(ccc3(168,168,168))
    rightTaskBkg:addChild(hasReward2)

    --明日可领
	if vo.version == 6 then
		local bgsp  = G_addSp(rightTaskBkg, ccp(G_getW(rightTaskBkg)/2, 15), "ac_mjcs_tomorrow_v6.png", {anchorCcp=ccp(0.5,0.5)})
		if acMjcsVoApi:ifLoginTodayReward() then
			bgsp:setVisible(false)
		else
			if acMjcsVoApi:ifTomorrowLoginReward() then
			else
				bgsp:setVisible(false)
		   end

		end
	end
    local tomorrowCan = GetTTFLabel(getlocal("activity_mjcs_tab1_des5"),fontSize)
	tomorrowCan:setAnchorPoint(ccp(0.5, 0.5))
    tomorrowCan:setPosition(ccp(G_getW(rightTaskBkg)/2, 30))
    rightTaskBkg:addChild(tomorrowCan,3)
	if vo.version == 6 then
		tomorrowCan:setColor(ccc3(255, 255, 255))
		tomorrowCan:setPositionY(15)
	end

    if acMjcsVoApi:ifLoginTodayReward() then
    	G_addNumTip(lotteryBtn2,ccp(lotteryBtn2:getContentSize().width-2,lotteryBtn2:getContentSize().height-2),true,1,0.9)
	 	hasReward2:setVisible(false)
	 	tomorrowCan:setVisible(false)
	else
    	if acMjcsVoApi:ifTomorrowLoginReward() then
	 		lotteryMenu2:setVisible(false)
	 		hasReward2:setVisible(false)
	 	else
	 		lotteryMenu2:setVisible(false)
			tomorrowCan:setVisible(false)
		end
	end
end

function acMjcsTab1:tick( ... )
	-- 跨天刷新
	local vo = acMjcsVoApi:getAcVo()
	if vo and activityVoApi:isStart(vo) == true and tonumber(base.serverTime) >= tonumber(vo.refreshTs)   then
		-- acMjcsVoApi:loginDaySpan()
		local function realSwitchSubTab()
			self:initUp()
			local recordPoint = self.tv:getRecordPoint()
			self.tv:reloadData()
			self.tv:recoverToRecordPoint(recordPoint)
		end
		acMjcsVoApi:requestInitData(realSwitchSubTab)
	end
end

function acMjcsTab1:dispose( )
	self.topforbidSp = nil
    self.layerNum = nil
    self.bgLayer = nil
    self.tv = nil
end