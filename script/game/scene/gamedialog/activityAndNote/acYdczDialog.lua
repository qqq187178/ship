acYdczDialog=commonDialog:new()

function acYdczDialog:new()
	local nc={}

	setmetatable(nc,self)
	self.__index=self

	-- G_aj("public/acYdcz/acYdcz_bkg1.jpg")
	-- G_aj("public/acYdcz/acYdcz_bkg2.jpg")
	G_ap("public/acYdcz/acYdczImage")
	CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("public/avtImages.plist")
    CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("public/avtImages2.plist")
	return nc
end

function acYdczDialog:doUserHandler()
	-- self.url=G_downloadUrl("active/ydczBg.jpg")
	self.cellHeightTb={}
	self.rewardList={}
	local rewardLv=acYdczVoApi:getRewardLv()
	local rlist=acYdczVoApi:getRewardList()
	for k,v in pairs(rlist) do
		local rewardTb=FormatItem(v,nil,true)
		table.insert(self.rewardList,rewardTb)
	end
	local maxLv=SizeOfTable(self.rewardList)
	self.cellNum=rewardLv+1 --奖励显示到当前解锁档位的下一档
	if self.cellNum>maxLv then
		self.cellNum=maxLv
	end
	self.unlockTb=acYdczVoApi:getRewardUnlockCfg()
end

function acYdczDialog:initTableView()

	self.panelLineBg:setVisible(false)

	G_addSp_noPlist(self.bgLayer, "public/acYdcz/acYdcz_bkg1.jpg", ccp(G_SW/2,G_SH-75), {anchorCcp=ccp(0.5,1), childNum=0})

	local date=G_getDate(base.serverTime)
	local timeStr=getlocal("activity_ydcz_countdown",{getlocal("month_name"..date.month),GetTimeStr(G_getIntervalTimeEOM(),true)})
	local acTimeLb=G_addWrapLb(self.bgLayer, ccp(G_SW/2,G_SH-115), timeStr, G_getLS(22,18), 450, {anchorCcp=ccp(0.5,0.5), childNum=5, lbType="center", lbTypeV="center"})

	--充值进度
	self:createRechargeLb()

	--叛军特有buff介绍
	local descMaxHeight=120
	local recharge,need=acYdczVoApi:getRecharge()
    local descTb={getlocal("activity_ydcz_rebelbuff",{need})}
	G_addLabelView(self.bgLayer,self.layerNum,ccp(210,G_SH-255-descMaxHeight/2),CCSizeMake(G_SW-230,descMaxHeight),descTb,{anchorCcp=ccp(0,0),fontsize=G_getLS(20,16)})

    -- local desTv,descHeight,tvHeight=G_LabelTableViewNew(CCSizeMake(G_VisibleSizeWidth-230,descMaxHeight),descTb,20,kCCTextAlignmentLeft,nil,nil,nil,true)
    -- desTv:setAnchorPoint(ccp(0,0))
    -- desTv:setTableViewTouchPriority(-(self.layerNum-1)*20-4)
	-- self.bgLayer:addChild(desTv,2)
	-- local offset=0
	-- if descHeight>descMaxHeight then
	-- 	offset=80
	-- end
    -- desTv:setMaxDisToBottomOrTop(offset)
    -- desTv:setPosition(210,G_VisibleSizeHeight-255-tvHeight/2)

	--叛军特有buff显示
	local function showBuffInfo()
	    require "luascript/script/game/scene/gamedialog/tipShowSmallDialog"
    	tipShowSmallDialog:showStrInfo(self.layerNum+1,true,true,nil,getlocal("rebelbuff_namestr"),{getlocal("rebelbuff_descstr")},nil,nil,nil,"ydcz")
	end
	local rebelBuffSp,activeLb=rebelVoApi:getRebelBuffSp(self.bgLayer,ccp(108,G_VisibleSizeHeight-250),2,self.layerNum,showBuffInfo)
	self.activeLb=activeLb

	local tvPosY=120
	self.tvWidth,self.tvHeight=616,G_VisibleSizeHeight-85-270-tvPosY
	local function callBack(...)
		return self:eventHandler(...)
    end
    local hd=LuaEventHandler:createHandler(callBack)
	self.tv=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(self.tvWidth,self.tvHeight),nil)
	self.tv:setAnchorPoint(ccp(0,0))
    self.tv:setPosition((G_VisibleSizeWidth-self.tvWidth)/2,tvPosY)
	self.tv:setTableViewTouchPriority(-(self.layerNum-1)*20-3)
	self.bgLayer:addChild(self.tv,2)

	local btnScale,priority=1,-(self.layerNum-1)*20-4
	--跳转充值
	local function goRecharge()
		vipVoApi:showRechargeDialog(self.layerNum+1)
		activityAndNoteDialog:closeAllDialog()
	end
	--升级奖励
	local function upgradeHandler()
		local function realUpgrade()
			local function refresh()
				self:refresh()
			end
			acYdczVoApi:ydczRewardUpgrade(refresh)
		end
		G_showSureAndCancle(self.layerNum+1,getlocal("activity_ydcz_upgrade"),realUpgrade,nil,{redCenterStr=getlocal("activity_ydcz_upgradeTip")})
	end
	local rechargeBtn=G_createBotton(self.bgLayer,ccp(G_VisibleSizeWidth/2+140,60),{getlocal("new_recharge_recharge_now"),G_getLS(20,16)},"newUI_btn4.png","newUI_btn4.png","newUI_btn4.png",goRecharge,btnScale,priority)
	self.upgradeBtn=G_createBotton(self.bgLayer,ccp(G_VisibleSizeWidth/2-140,60),{getlocal("activity_ydcz_upgradeReward"),G_getLS(20,16)},"newUI_btn5.png","newUI_btn5.png","newUI_btn5.png",upgradeHandler,btnScale,priority)
	local flag=acYdczVoApi:isCanUpgrade()
	self.upgradeBtn:setEnabled(flag)
end

function acYdczDialog:createRechargeLb()

	local recharge,need=acYdczVoApi:getRecharge()
	local str=""
	if recharge<need then
		str=getlocal("activity_ydcz_recharge",{recharge,need})
	else
		str=getlocal("activity_ydcz_rechargefull")
	end

	if G_isNull(self.rechargeLb) == false then
		self.rechargeLb:setString(str)
	else
		self.rechargeLb = G_addWrapLb(self.bgLayer, ccp(G_SW/2,G_SH-145), str, 22, G_SW-60, {anchorCcp=ccp(0.5,1), childNum=2, lbType="center", lbTypeV="top"})
	end
end

function acYdczDialog:getCellHeight(idx)
	do return 265 end
	-- if self.cellHeightTb[idx]==nil then
	-- 	local rewardTb=self.rewardList[idx]
	-- 	local num=SizeOfTable(rewardTb)
	-- 	local stateLb,lbheight=self:getRewardStateLb(idx)
	-- 	self.cellHeightTb[idx]=32+6+10
	-- 	local statelbh=lbheight+20
	-- 	local rh=math.ceil(num/5)*80+(math.ceil(num/5)-1)*10+20 --奖励所占的高度
	-- 	local cuph=200 --奖杯的高度
	-- 	if (rh+statelbh)>cuph then
	-- 		self.cellHeightTb[idx]=self.cellHeightTb[idx]+rh+statelbh
	-- 	else
	-- 		self.cellHeightTb[idx]=self.cellHeightTb[idx]+cuph
	-- 	end
	-- end
	-- return self.cellHeightTb[idx]
end

function acYdczDialog:getRewardStateLb(rid)
    local avtId,subId
    if self.unlockTb[rid] then
    	avtId,subId=self.unlockTb[rid][1],self.unlockTb[rid][2]
    end
	local state=acYdczVoApi:getRewardState(rid)
	local stateStr,colorTb="",G_ColorWhite
	if state==5 or state==6 then
		if state==5 then
			colorTb=G_ColorGray2
		elseif state==6 then
			colorTb=G_newYellowColor
		end
		stateStr=getlocal("activity_ydcz_reward_state"..state)
	else
		local nameStr,nameColor=achievementVoApi:getAvtNameStrAndColor(1,avtId,subId)
		if state==1 then
			colorTb=G_ColorGray2
		elseif state==2 then
			colorTb=G_newYellowColor
		elseif state==3 then
			colorTb=G_ColorGreen
		elseif state==4 then
			colorTb=G_ColorRed
		end
		stateStr=getlocal("activity_ydcz_reward_state"..state,{nameStr})
	end
	local stateLb=GetTTFLabelWrap(stateStr,G_getLS(22,18),CCSizeMake(450,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop)
	stateLb:setColor(colorTb)
	local lbheight = G_getH(stateLb)
	return stateLb,lbheight,state
end

function acYdczDialog:eventHandler(handler,fn,idx,cel)
	if fn=="numberOfCellsInTableView" then
		return self.cellNum
	elseif fn=="tableCellSizeForIndex" then
		return CCSizeMake(self.tvWidth,self:getCellHeight(idx+1))
	elseif fn=="tableCellAtIndex" then
        local cell=CCTableViewCell:new()
        cell:autorelease()

        local rid=idx+1
        local cellHeight=self:getCellHeight(rid)
    	local itemBg=G_addSp_noPlist(cell, "public/acYdcz/acYdcz_bkg2.jpg", ccp(self.tvWidth/2,cellHeight/2), {anchorCcp=ccp(0.5,0.5), childNum=1})

		--奖励标题
		local titleLb=GetTTFLabelWrap(getlocal("activity_ydcz_rewardTitle",{rid}),G_getLS(20,16),CCSizeMake(400,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
		titleLb:setAnchorPoint(ccp(0,0.5))
		titleLb:setPosition(15,itemBg:getContentSize().height-19)
		itemBg:addChild(titleLb)
		
        local avtId,subId
        if self.unlockTb[rid] then
        	avtId,subId=self.unlockTb[rid][1],self.unlockTb[rid][2]
        end
		local stateLb,lbheight,state=self:getRewardStateLb(rid)
	  	stateLb:setAnchorPoint(ccp(0,1))
		itemBg:addChild(stateLb)
		local rewardTb=self.rewardList[rid]
		local num=SizeOfTable(rewardTb)

		local iconWidth,offx,offy=80,10,10
		local statelbh=lbheight+20
		local rh=math.ceil(num/5)*iconWidth+(math.ceil(num/5)-1)*offy+20 --奖励所占的高度
		local cuph=200 --奖杯的高度
        --跳转成就系统页面
        local function goAvtDialog()
        	if self and self.tv and self.tv:getScrollEnable()==true and self.tv:getIsScrolled()==false then
	        	if avtId==nil or subId==nil then
	        		do return end
	        	end
				-- if state==1 or state==5 then --奖励过期的话不触发点击事件
				-- 	do return end
				-- end
	        	G_goToDialog2New("personAvt",self.layerNum,true,avtId,subId)
        	end
        end
        local avtState
        if avtId and subId then --默认解锁
        	avtState=achievementVoApi:getAvtState(1,avtId,subId)
        end
    	local avtSp=achievementVoApi:getAvtSimpleIcon(avtId,subId,nil,goAvtDialog,avtState)    
        avtSp:setTouchPriority(-(self.layerNum-1)*20-2)
        avtSp:setAnchorPoint(ccp(0.5,0.5))
        itemBg:addChild(avtSp)

		if acYdczVoApi:getRewardLv()<rid then --未解锁的做动作
        	local cuplightSp=tolua.cast(avtSp:getChildByTag(102),"CCSprite")
  			if cuplightSp then
  				for i=1,2 do
  					local acArr=CCArray:create()
		         	local fadeOut=CCFadeOut:create(0.5)
		            local fadeIn=CCFadeIn:create(0.5)
		            acArr:addObject(fadeOut)
		            acArr:addObject(fadeIn)
		            acArr:addObject(CCDelayTime:create(0.5))
		            local seq=CCSequence:create(acArr)
		            if i==1 then
		            	avtSp:runAction(CCRepeatForever:create(seq))
		            else
		            	cuplightSp:runAction(CCRepeatForever:create(seq))
		            end
  				end
  			end
        end

        local centerY=G_getH(itemBg)-70-70
    	avtSp:setPosition(90,centerY)

        local bgWidth,bgHeight=20+5*iconWidth+4*offx,rh
    	local rewardBg=LuaCCScale9Sprite:createWithSpriteFrameName("newUI_bkg6.png",CCRect(13,13,2,2),function () end)
		rewardBg:setContentSize(CCSizeMake(bgWidth,bgHeight))
		rewardBg:setAnchorPoint(ccp(0,0.5))
		rewardBg:setOpacity(0)
		itemBg:addChild(rewardBg)
		
		local leftPosX=156
		if (rh/2+statelbh)>centerY then
			stateLb:setPosition(leftPosX+10,10+lbheight)
			rewardBg:setPosition(leftPosX,stateLb:getPositionY()+10+bgHeight/2)
		else
			rewardBg:setPosition(leftPosX,centerY)
			stateLb:setPosition(leftPosX+10,centerY-bgHeight/2-10)
		end

		for k,v in pairs(rewardTb) do
			local posx,posy=20+((k-1)%5)*(iconWidth+offx),bgHeight-10-math.floor((k-1)/5)*(iconWidth+offy)
			local function checkIsScrollFunc()
				if self.tv and self.tv:getScrollEnable()==true and self.tv:getIsScrolled()==true then
					return false
				end
			end
			local iconSp=G_getItemIcon(v,100,true,self.layerNum+1,checkIsScrollFunc)
			iconSp:setAnchorPoint(ccp(0,1))
			iconSp:setTouchPriority(-(self.layerNum-1)*20-2)
			iconSp:setScale(iconWidth/iconSp:getContentSize().width)
			iconSp:setPosition(posx,posy)
			rewardBg:addChild(iconSp)

            local numLb=GetTTFLabel(FormatNumber(v.num),20)
            numLb:setAnchorPoint(ccp(1,0))
            numLb:setPosition(ccp(iconSp:getContentSize().width-5,0))
            iconSp:addChild(numLb,2)
            local numBg=LuaCCScale9Sprite:createWithSpriteFrameName("BlackBg.png",CCRect(2,2,2,2),function () end)
            numBg:setAnchorPoint(ccp(1,0))
            numBg:setContentSize(CCSizeMake(numLb:getContentSize().width+5,numLb:getContentSize().height-5))
            numBg:setPosition(ccp(iconSp:getContentSize().width-5,5))
            numBg:setOpacity(150)
            iconSp:addChild(numBg,1)
		end
        local tipBg,tipStr,color
		local flag=acYdczVoApi:isRewardReceived(rid)
        if flag==true then
        	tipStr=getlocal("activity_ydcz_rewarded")
        	tipBg=CCSprite:createWithSpriteFrameName("ac_ydcz_stateBg.png")
        	color=G_ColorRed
        elseif state>=1 then --已过期
        	tipBg=GraySprite:createWithSpriteFrameName("ac_ydcz_stateBg.png")
        	color=G_ColorGray2
			if state==1 or state==5 then
	        	tipStr=getlocal("expireDesc")
	     	elseif state==2 then
	     		local acVo=acYdczVoApi:getAcVo()
	     		if (acVo.rid or 0)<=0 then
	        		tipStr=getlocal("activity_ydcz_noGive")
	        	else
		        	tipStr=getlocal("activity_ydcz_nextReward")
	     		end
			elseif state==3 or state==4 then
	        	tipStr=getlocal("activity_ydcz_noReward")
			end
        end
        if tipBg and tipStr and color then
            tipBg:setPosition(self.tvWidth-tipBg:getContentSize().width/2-10,cellHeight-60)
            tipBg:setRotation(22)
            itemBg:addChild(tipBg,3)
            local tipLb=GetTTFLabelWrap(tipStr,20,CCSizeMake(tipBg:getContentSize().width-10,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
            tipLb:setColor(color)
            tipLb:setPosition(getCenterPoint(tipBg))
            tipBg:addChild(tipLb)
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

function acYdczDialog:refresh()
	if self.tv then
		local maxLv=SizeOfTable(self.rewardList)
		local rewardLv=acYdczVoApi:getRewardLv()
		self.cellNum=rewardLv+1 --奖励显示到当前解锁档位的下一档
		if self.cellNum>maxLv then
			self.cellNum=maxLv
		end
		self.cellHeightTb={}
       	local recordPoint=self.tv:getRecordPoint()
        self.tv:reloadData()
        self.tv:recoverToRecordPoint(recordPoint)
	end
	if self.upgradeBtn then
		local flag=acYdczVoApi:isCanUpgrade()
		self.upgradeBtn:setEnabled(flag)
	end
	if self.activeLb and tolua.cast(self.activeLb,"CCLabelTTF") then
		local flag=playerVoApi:isRebelBuffActive()
		if flag==false then
			local activeStr,color=getlocal("serverwarteam_notActivated"),G_ColorWhite
			self.activeLb:setString(activeStr)
			self.activeLb:setColor(color)
		end
	end
end

function acYdczDialog:tick()
	local flag=acYdczVoApi:isCurrentMonth()
	if flag==false then --跨月清空数据
		acYdczVoApi:reset()
		self:refresh()
		self:createRechargeLb() --跨月的话刷新一下充值进度
	end
end

function acYdczDialog:dispose()
	-- self.cellNum=nil
	-- self.cellHeightTb=nil
	-- self.rewardList=nil
	-- self.unlockTb=nil
	-- self.tvWidth=nil
	-- self.tvHeight=nil
	-- self.cellHeight=nil
	-- self.tv=nil
	-- self.activeLb=nil
    -- spriteController:removePlist("public/avt_images.plist")
    -- spriteController:removeTexture("public/avt_images.png")
    -- spriteController:removePlist("public/avt_images1.plist")
    -- spriteController:removeTexture("public/avt_images1.png")
	-- spriteController:removePlist("public/youhuaUI4.plist")
   	-- spriteController:removeTexture("public/youhuaUI4.png")
	-- spriteController:removePlist("public/acydcz_images.plist")
   	-- spriteController:removeTexture("public/acydcz_images.png")

	self = nil

	G_rp("public/acYdcz/acYdczImage")
	G_rj("public/acYdcz/acYdcz_bkg1.jpg")
	G_rj("public/acYdcz/acYdcz_bkg2.jpg")

end