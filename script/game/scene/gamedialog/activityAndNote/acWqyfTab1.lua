acWqyfTab1=commonDialog:new()

function acWqyfTab1:new()
	local nc={}
    setmetatable(nc, self)
	self.__index=self

	return nc
end	

function acWqyfTab1:init(layerNum,parent)
    self.bgLayer=CCLayer:create()
    self.layerNum=layerNum
    self.parent=parent

    self:initTableView()
    return self.bgLayer
end

function acWqyfTab1:initTableView()
    local vo = acWqyfVoApi:getAcVo()
    local topBkg = G_addSp(self.bgLayer, ccp(0,G_SH-150), "acWqyf_banner_new.png", {anchorCcp=ccp(0,1), childNum=0})
    local bkgW = G_getW(topBkg)
    local bkgH = G_getH(topBkg)
    local bkgSp = G_addSp_noPlist(self.bgLayer, "public/acWqyf_bkg_new.jpg", ccp(0,G_getPy(topBkg)-bkgH), {anchorCcp=ccp(0,1), childNum=0})
    bkgSp:setScaleY(G_getPy(bkgSp)/G_getH(bkgSp))

    local timeLb1,timeLb2 =G_addAcTime(self.bgLayer, vo.st, vo.acEt, ccp(G_SW/2, G_SH - 160), {anchorCcp=ccp(0.5,1), type=1, fsize=22})
    timeLb1:setColor(G_ColorBlue)
    timeLb2:setColor(G_attributeColor)

    G_addInfoBtn(self.bgLayer, self.layerNum+1, ccp(G_SW - 35, G_SH-190), 3, "ac_wqyf_info",{touchNum=9, scale=1})

    local awSy=G_SH-780
	local function showAWInfo(hd,fn,idx)
		smallDialog:showAlienWeaponInfoDialog(CCSizeMake(600,700),true,self.layerNum+1,{id=vo.awId,lv=0,sLv=0})
	end
    self.awSp = G_addSp(self.bgLayer, ccp(G_SW*0.5,awSy), "alienWeapon_"..vo.awId..".png", {anchorCcp=ccp(0.5,0), childNum=1, layerNum=self.layerNum, touchNum=5, callFun=showAWInfo})
    local mvTo6=CCMoveTo:create(1,ccp(G_VisibleSizeWidth*0.5,awSy))
    local mvBack6=CCMoveTo:create(1,ccp(G_VisibleSizeWidth*0.5,awSy+20))
    local seq6=CCSequence:createWithTwoActions(mvTo6,mvBack6)
    self.awSp:runAction(CCRepeatForever:create(seq6))

    -- self:addEffs(awSy)

    local nameSp = G_addSp(self.bgLayer, ccp(G_SW*0.5,G_getPy(self.awSp)-30), "acWqyf_nameBkg_new.png", {anchorCcp=ccp(0.5,1), childNum=1})
    local nameLb = G_addWrapLb(nameSp, G_getC(nameSp), getlocal("alienWeapon_name_"..vo.awId), 20, 280, {anchorCcp=ccp(0.5, 0.5),lbType="center"})

    local upLb=getlocal("ac_wqyf_desc",{getlocal("alienWeapon_name_"..vo.awId)})
    local desTv, desLabel = G_LabelTableView(CCSizeMake(bkgW-40, 80),upLb,22,kCCTextAlignmentLeft)
    topBkg:addChild(desTv)
    desTv:setPosition(ccp(20,5))
    desTv:setTableViewTouchPriority(-(self.layerNum-1)*20-4)
    desTv:setMaxDisToBottomOrTop(120)

    local function btnClick(tag,object)
    	if G_checkClickEnable()==false then
            do
                return
            end
        else
            base.setWaitTime=G_getCurDeviceMillTime() -- 防止两个按钮同时被点击
        end
        PlayEffect(audioCfg.mouseClick)

        local cost
        local num
        if tag==1 then
	        cost = vo.cost1
	        num = 1
        elseif tag==2 then
        	cost = vo.cost2
        	num=10
        else
        	cost=0
        	num=1
        end
		if cost>playerVoApi:getGems() then
			GemsNotEnoughDialog(nil,nil,cost-playerVoApi:getGems(),self.layerNum+1,cost,nil)
			return
		end

		local function getRawardCallback(fn,data)
			local ret,sData = base:checkServerData(data)
			if ret==true then
				if sData and sData.data and sData.data.wqyf then
					acWqyfVoApi:updata(sData.data.wqyf)
				
            		local playerGem=playerVoApi:getGems()
    				playerVoApi:setGems(playerGem-cost)

					local report = sData.data.wqyf.reward
					local reward = {}
                    for k,v in pairs(report) do
                        local item = FormatItem(v)
                        table.insert(reward,item[1])
                        G_addPlayerAward(item[1].type,item[1].key,item[1].id,item[1].num,true)
                    end
                    
                    if tag==1 or tag==3 then
						self:playEffect_hand(reward,true)
					else
                        self:playEffect_hand(reward,false)
					end
				end
			end
		end

        local freeNum=0
	    local isFree = acWqyfVoApi:isFree()
	    if isFree==true then
	    	freeNum=1
	    end
	    socketHelper:wqyf_lottery(freeNum,num,getRawardCallback)
    end

    local btnItem1=GetButtonItem("newUI_btn1.png","newUI_btn1.png","newUI_btn1.png",btnClick,1,getlocal("ac_wqyf_btn1"),18)
	btnItem1:setAnchorPoint(ccp(0.5,0))
	self.btnItem1=btnItem1
	local btn1=CCMenu:createWithItem(btnItem1);
	btn1:setTouchPriority(-(self.layerNum-1)*20-4);
	btn1:setPosition(ccp(G_VisibleSizeWidth/2-150,30))
	self.bgLayer:addChild(btn1)

	local goldIconAddH=18
	local goldIcon1 = CCSprite:createWithSpriteFrameName("IconGold.png")
	goldIcon1:setAnchorPoint(ccp(0,0.5))
	goldIcon1:setPosition(btnItem1:getContentSize().width/2+10,btnItem1:getContentSize().height+goldIconAddH)
	btnItem1:addChild(goldIcon1)

	local costLb1 = GetTTFLabel(vo.cost1, 25)
	costLb1:setAnchorPoint(ccp(1,0.5))
	costLb1:setPosition(ccp(btnItem1:getContentSize().width/2,btnItem1:getContentSize().height+goldIconAddH))
	btnItem1:addChild(costLb1)
	self.costLb1=costLb1

	local btnItem2=GetButtonItem("newUI_btn1.png","newUI_btn1.png","newUI_btn1.png",btnClick,2,getlocal("ac_wqyf_btn2"),18)
	btnItem2:setAnchorPoint(ccp(0.5,0))
	self.btnItem2=btnItem2
	local btn2=CCMenu:createWithItem(btnItem2);
	btn2:setTouchPriority(-(self.layerNum-1)*20-4);
	btn2:setPosition(ccp(G_VisibleSizeWidth/2+150,30))
	self.bgLayer:addChild(btn2)

	local goldIcon2 = CCSprite:createWithSpriteFrameName("IconGold.png")
	goldIcon2:setAnchorPoint(ccp(0,0.5))
	goldIcon2:setPosition(btnItem2:getContentSize().width/2+15,btnItem2:getContentSize().height+goldIconAddH)
	btnItem2:addChild(goldIcon2)

	local costLb2 = GetTTFLabel(vo.cost2, 25)
	costLb2:setAnchorPoint(ccp(1,0.5))
	costLb2:setPosition(ccp(btnItem2:getContentSize().width/2+5,btnItem2:getContentSize().height+goldIconAddH))
	btnItem2:addChild(costLb2)
	self.costLb2=costLb2

	local freeItem=GetButtonItem("newUI_btn3.png","newUI_btn3.png","newUI_btn3.png",btnClick,3,getlocal("activity_equipSearch_free_btn"),18)
	freeItem:setAnchorPoint(ccp(0.5,0))
	self.freeItem=freeItem
	local freeBtn=CCMenu:createWithItem(freeItem);
	freeBtn:setTouchPriority(-(self.layerNum-1)*20-4);
	freeBtn:setPosition(ccp(G_VisibleSizeWidth/2-150,30))
	self.bgLayer:addChild(freeBtn)

	--显示奖励预览
	local function touchReward()
        if G_checkClickEnable()==false then
            do
                return
            end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        require "luascript/script/game/scene/gamedialog/activityAndNote/acNationalDayAwardDialog"

        local report = vo.showList
        local reward = FormatItem(report,true,true)
        local sd=acNationalDayAwardDialog:new()
        sd:init(true,true,self.layerNum+1,getlocal("super_weapon_challenge_reward_preview"),"TankInforPanel.png",CCSizeMake(600,800),CCRect(130, 50, 1, 1),reward)
    end

    local awardBtn=GetButtonItem("acWqyf_reward.png","acWqyf_reward.png","acWqyf_reward.png",touchReward,nil,"",25,11)
    awardBtn:setAnchorPoint(ccp(1,1))
    local awardMenu=CCMenu:createWithItem(awardBtn)
    awardMenu:setTouchPriority(-(self.layerNum-1)*20-4)
    awardMenu:setPosition(ccp(G_VisibleSizeWidth-20,G_getH(bkgSp)-20))
    bkgSp:addChild(awardMenu)

    local function callRequest()
    	 -- 添加抽奖记录
	    local function callback(fn,data)
	        local ret,sData = base:checkServerData(data)
			if ret==true then
				if sData and sData.data and sData.data.wqyf then
					acWqyfVoApi:updata(sData.data.wqyf)
				end
	        	local function showNoRecord()
		            smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("activity_huoxianmingjiang_log_tip0"),30)
		        end
		        local log = sData.data.report
		        if log==nil or log[1]==nil then
		            showNoRecord()
		            do return end
		        end

		        local record={}
		        for k,v in pairs(log) do
		        	-- local ad = v[2]
		         --    reward=FormatItem(ad)
                    local reward={}
		            local color = {G_ColorWhite}
		            local titleS = getlocal("activity_refitplan_chou_one")
		            if v[3]>1 then
		            	titleS = getlocal("activity_refitplan_chou_ten")
		            end
                    for m,n in pairs(v[2]) do
                        table.insert(reward,FormatItem(n)[1])
                    end
		            table.insert(record,{award=reward,desc=titleS,time=v[1],colorTb=color})
		        end
		        -- local function sortFunc(a,b)
		        --     if a and b and a.time and b.time then
		        --         return tonumber(a.time)>tonumber(b.time)
		        --     end
		        -- end
		        -- table.sort(record,sortFunc)
		        local function confirmHandler()
		        end
		        require "luascript/script/game/scene/gamedialog/activityAndNote/acMingjiangpeiyangSmallDialog"
		        acMingjiangpeiyangSmallDialog:showRewardsRecordDialog("TankInforPanel.png",CCSizeMake(550,G_VisibleSizeHeight-300),CCRect(130, 50, 1, 1),getlocal("activity_customLottery_RewardRecode"),record,false,self.layerNum+1,confirmHandler,true,10)
	        end
	    end
    	socketHelper:wqyf_getReportLog(callback)
    end

    local heroInfoItem = GetButtonItem("acWqyf_log.png","acWqyf_log.png","acWqyf_log.png",callRequest,11,nil,nil)
    heroInfoItem:setAnchorPoint(ccp(0,1))
    local heroMenu = CCMenu:createWithItem(heroInfoItem)
    heroMenu:setPosition(ccp(20,awardMenu:getPositionY()))
    heroMenu:setTouchPriority(-(self.layerNum-1)*20-4)
    bkgSp:addChild(heroMenu)

    local shenRd=FormatItem(vo.extrareward)[1]
    local shenHedescLb=GetTTFLabel(getlocal("sh_wqyf_shenHeDesc",{shenRd.name}),20)
    shenHedescLb:setAnchorPoint(ccp(0.5,0))
    shenHedescLb:setPosition(ccp(G_VisibleSizeWidth*0.5,135))
    shenHedescLb:setColor(ccc3(211,211,211))
    self.bgLayer:addChild(shenHedescLb,10)

    local touchDialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10, 10, 1, 1),function()end);
    touchDialogBg:setTouchPriority(-(self.layerNum-1)*20-8)
    local rect1=CCSizeMake(G_VisibleSizeWidth,G_VisibleSizeHeight)
    touchDialogBg:setContentSize(rect1)
    touchDialogBg:setOpacity(0)
    touchDialogBg:setAnchorPoint(ccp(0,0))
    touchDialogBg:setPosition(ccp(9999,0))
    self.bgLayer:addChild(touchDialogBg,8);
    self.touchDialogBg=touchDialogBg

    self:updateUI()
end

function acWqyfTab1:showOneAward(item)
    self:updateUI()
    require "luascript/script/game/scene/gamedialog/activityAndNote/acMingjiangpeiyangSmallDialog"    
    local titleStr=getlocal("activity_wheelFortune4_reward")
    local content={}
    for k,v in pairs(item) do
        table.insert(content,{award=v})                        
    end
    acMingjiangpeiyangSmallDialog:initGetRewardItemsDialog_new("acWqyf_result_new.png",CCSizeMake(560,654),CCRect(130,50,1,1),titleStr,rewardPromptStr,bottomStr,content,false,self.layerNum+1,nil,getlocal("confirm"),nil,nil,nil,nil,true,false)
end

function acWqyfTab1:showTenSearch(reward)
	local function nilFunc()
		if self.isAction==false then
            for k,v in pairs(self.spTb) do
                v:stopAllActions()
                v:setScale(100/v:getContentSize().width)
                self.isAction=true

                if self.guangSpTb[k] then
                    self.guangSpTb[k]:stopAllActions()
                    self.guangSpTb[k]:setScale(1.2)
                    local rotateBy = CCRotateBy:create(4,360)
                    local reverseBy = rotateBy:reverse()
                    self.guangSpTb[k]:runAction(CCRepeatForever:create(reverseBy))
                end
            end
            self.okBtn:setVisible(true)
        end
	end
	local tenBkg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackBg.png",CCRect(2,2,2,2),nilFunc)
	tenBkg:setTouchPriority(-(self.layerNum-1)*20-9)
	local rect=CCSizeMake(G_VisibleSizeWidth,G_VisibleSizeHeight)
	tenBkg:setContentSize(rect)
	tenBkg:setOpacity(200)
	tenBkg:setAnchorPoint(ccp(0,0))
	tenBkg:setPosition(ccp(0,0))
	self.bgLayer:addChild(tenBkg,10)
	tenBkg:setPosition(ccp(0,0))
	tenBkg:setVisible(false)

	self:runTenAction(reward, tenBkg)
end

function acWqyfTab1:runTenAction(reward,tenBkg)
	tenBkg:setVisible(true)
	local titlesubH=250-80
	local subH = 380-80
	if(G_isIphone5()==false and G_isIphoneX()==false)then
		titlesubH=150-80
		subH = 260-80
	end
	local titleLb = GetTTFLabelWrap(getlocal("activity_chunjiepansheng_getReward") .. ":",30,CCSizeMake(500,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
    titleLb:setPosition(ccp(320,tenBkg:getContentSize().height-titlesubH))
    titleLb:setColor(G_ColorYellowPro)
    tenBkg:addChild(titleLb)

    if self.bottomStr and self.bottomStr~="" then
	  local bottomLb = GetTTFLabel(self.bottomStr, 22)
	  bottomLb:setColor(G_ColorEquipBlue)
	  bottomLb:setAnchorPoint(ccp(0.5,0.5))
	  bottomLb:setPosition(ccp(320,tenBkg:getContentSize().height-titlesubH-30))
	  tenBkg:addChild(bottomLb)
	end

    self.isAction = false

    local spTb={}
    local guangSpTb={}
    -- local guangSpTb2={}
    
    local everyH=180
    local startH=tenBkg:getContentSize().height-subH
    for k,v in pairs(reward) do
        
        local i=math.ceil(k/3)
        local j=k%3
        if j==0 then
            j=3
        end

        local sp,scale = G_getItemIcon(v,100,false)
        tenBkg:addChild(sp,4)
       
        -- sp:setAnchorPoint(ccp(0,0.5))
        sp:setPosition(68+(j-1)*200+50, startH-(i-1)*everyH)
        if k==SizeOfTable(reward) then
            sp:setPosition(68+(2-1)*200+50, startH-(i-1)*everyH)
        end

        local gsize = 22
        if G_getCurChoseLanguage()~="cn" and G_getCurChoseLanguage()~="tw" then
            gsize = 18
        end
        local nameLb = GetTTFLabelWrap(v.name .. "x" .. v.num,gsize,CCSizeMake(150,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
        nameLb:setPosition(ccp(sp:getContentSize().width/2,-40))
        sp:addChild(nameLb)
        
        sp:setScale(0.0001)
        nameLb:setScale(1/scale)
        table.insert(spTb,sp)

        local flag = self:isAddHuangguang(v.key,v.num)
        if flag == true then
            local guangSp = CCSprite:createWithSpriteFrameName("AperturePhoto.png")
            tenBkg:addChild(guangSp,1)
            guangSp:setPosition(68+(j-1)*200+50, startH-(i-1)*everyH)
            if k==SizeOfTable(reward) then
                guangSp:setPosition(68+(2-1)*200+50, startH-(i-1)*everyH)
            end
            guangSp:setScale(0.0001)
            guangSpTb[k]=guangSp
        end
    end

    for k,v in pairs(spTb) do
        local time = (k-1)*0.2

         if guangSpTb[k] then
            local delay=CCDelayTime:create(time)
            local scaleTo1 = CCScaleTo:create(0.6,2)
            local scaleTo2 = CCScaleTo:create(0.1,1.6)
            local acArr=CCArray:create()
            acArr:addObject(delay)
            acArr:addObject(scaleTo1)
            acArr:addObject(scaleTo2)

            local function callback()
                local rotateBy = CCRotateBy:create(4,360)
                local reverseBy = rotateBy:reverse()
                guangSpTb[k]:setScale(1.2)
                guangSpTb[k]:runAction(CCRepeatForever:create(reverseBy))
                -- guangSpTb[k]:runAction(CCRepeatForever:create(rotateBy))
            end
            local callFunc=CCCallFunc:create(callback)
            acArr:addObject(callFunc)

            local seq=CCSequence:create(acArr)
            guangSpTb[k]:runAction(seq)
        end

        local delay=CCDelayTime:create(time)
        local scale1=120/v:getContentSize().width
     	local scale2=100/v:getContentSize().width
        local scaleTo1 = CCScaleTo:create(0.3,scale1)
        local scaleTo2 = CCScaleTo:create(0.05,scale2)
        local acArr=CCArray:create()
        acArr:addObject(delay)
        acArr:addObject(scaleTo1)
        acArr:addObject(scaleTo2)
        if k==SizeOfTable(reward) then
            local function callback()
                self.isAction=true
                self.okBtn:setVisible(true)
            end
            local callFunc=CCCallFunc:create(callback)
            acArr:addObject(callFunc)
        end
        local seq=CCSequence:create(acArr)
        v:runAction(seq)
    end

    self.guangSpTb=guangSpTb
    -- self.guangSpTb2=guangSpTb2
    self.spTb=spTb

    local function ok()
    	if G_checkClickEnable()==false then
		    do
		        return
		    end
		else
		    base.setWaitTime=G_getCurDeviceMillTime()
		end
        tenBkg:removeFromParentAndCleanup(true)
        tenBkg=nil
        self:updateUI()
    end

    local okItem=GetButtonItem("BtnOkSmall.png","BtnOkSmall_Down.png","BtnOkSmall.png",ok,nil,getlocal("confirm"),25,100)
    local okBtn=CCMenu:createWithItem(okItem)
    okBtn:setTouchPriority(-(self.layerNum+1)*20-1)
    okBtn:setAnchorPoint(ccp(0.5,0.5))
    tenBkg:addChild(okBtn)
    okBtn:setVisible(false)
    self.okBtn=okBtn
    local okLabel = tolua.cast(okItem:getChildByTag(100),"CCLabelTTF")
    okLabel:setPosition(ccp(okItem:getContentSize().width/2,okItem:getContentSize().height/2 + 5))
    okBtn:setPosition(ccp(tenBkg:getContentSize().width/2,50))
end

function acWqyfTab1:isAddHuangguang(key,num)
	local flag=false
    local vo=acWqyfVoApi:getAcVo()
    local award=FormatItem(vo.flashItem)

    for k,v in pairs(award) do
        if v.key==key then
            flag=true
        end
    end
    return flag
end

function acWqyfTab1:playEffect_hand(item,isOne)
    if self==nil or self.bgLayer==nil then
        do return end
    end
    if self.touchDialogBg then
        self.touchDialogBg:setPosition(ccp(0,0))
    end

    local effectSp1=CCSprite:createWithSpriteFrameName("dianjiss_0.png")
    local dustArr1=CCArray:create()
    for k1=0,11 do
        local nameStr1="dianjiss_"..k1..".png"
        local frame1 = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName(nameStr1)
        dustArr1:addObject(frame1)
    end
    local animation1=CCAnimation:createWithSpriteFrames(dustArr1)
    animation1:setDelayPerUnit(0.1)
    local animate1=CCAnimate:create(animation1)
    -- local repeatForever1=CCRepeatForever:create(animate1)
    effectSp1:setScale(2)
    effectSp1:runAction(animate1)
    effectSp1:setAnchorPoint(ccp(0.5,0))
    effectSp1:setPosition(ccp(G_VisibleSizeWidth*0.5,self.awSp:getPositionY()-150))
    self.bgLayer:addChild(effectSp1,10)

    local function callFun1()
        if self and self.touchDialogBg then
            self.touchDialogBg:setPosition(ccp(9999,0))
        end
        if isOne==true then
    	   self:showOneAward(item)
        else
            self:showTenSearch(item)
        end
    end
    local delayTime = CCDelayTime:create(1.1)
    local callBack1 = CCCallFunc:create(callFun1)
	local acArr = CCArray:create()
    acArr:addObject(delayTime)
    acArr:addObject(callBack1)
    local seq = CCSequence:create(acArr)
    self.bgLayer:runAction(seq)

end

function acWqyfTab1:checkCost()
	local vo=acWqyfVoApi:getAcVo()
	local goldNum1=vo.cost1
	local goldNum2=vo.cost2
	local haveCost = playerVoApi:getGems()
	if acWqyfVoApi:isFree()==true then
		if self.freeItem then
			self.freeItem:setVisible(true)
			self.freeItem:setEnabled(true)
		end
		if self.btnItem1 then
			self.btnItem1:setEnabled(false)
			self.btnItem1:setVisible(false)
		end
		if self.btnItem2 then
			self.btnItem2:setEnabled(false)
		end
	else
		if self.freeItem then
			self.freeItem:setEnabled(false)
			self.freeItem:setVisible(false)
		end
		
		if self.btnItem1 then
			self.btnItem1:setEnabled(true)
			self.btnItem1:setVisible(true)
		end
		if self.btnItem2 then
			self.btnItem2:setEnabled(true)
		end

		if self.costLb1 then
			if goldNum1>haveCost then
				self.costLb1:setColor(G_ColorRed)
			else
				self.costLb1:setColor(G_ColorWhite)
			end
		end
		
	end

	if self.costLb2 then
		if goldNum2<=haveCost then
			self.costLb2:setColor(G_ColorWhite)
		else
			self.costLb2:setColor(G_ColorRed)
		end
	end
	
end

function acWqyfTab1:addEffs(awSy)
    local vo = acWqyfVoApi:getAcVo()

    local effectSp1=CCSprite:createWithSpriteFrameName("rrrew_0.png")
    local dustArr1=CCArray:create()
    for k1=0,9 do
        local nameStr1="rrrew_"..k1..".png"
        local frame1 = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName(nameStr1)
        dustArr1:addObject(frame1)
    end
    local animation1=CCAnimation:createWithSpriteFrames(dustArr1)
    animation1:setDelayPerUnit(0.1)
    local animate1=CCAnimate:create(animation1)
    local repeatForever1=CCRepeatForever:create(animate1)
    effectSp1:runAction(repeatForever1)
    effectSp1:setAnchorPoint(ccp(0.5,0.5))
    effectSp1:setPosition(ccp(G_VisibleSizeWidth*0.5,awSy-30))
    -- if vo and (vo.cfg == 16 or vo.cfg == 17) then
    --     effectSp1:setPosition(ccp(G_VisibleSizeWidth*0.5,awSy+90))
    -- end
    self.bgLayer:addChild(effectSp1)

    local lignt_left = LuaCCSprite:createWithSpriteFrameName("diand_0.png",function()end)
    lignt_left:setAnchorPoint(ccp(0.5,0.5))
    lignt_left:setPosition(G_VisibleSizeWidth*0.5-104,awSy-213)
    -- if vo and (vo.cfg == 16 or vo.cfg == 17) then
    --     lignt_left:setPosition(G_VisibleSizeWidth*0.5-104,awSy-93)
    -- end
    self.bgLayer:addChild(lignt_left)

    local fadeOut2=CCTintTo:create(1,150,150,150)
    local fadeIn2=CCTintTo:create(1,255,255,255)
    local seq2=CCSequence:createWithTwoActions(fadeOut2,fadeIn2)
    lignt_left:runAction(CCRepeatForever:create(seq2))

    -- local scaleto2 = CCScaleTo:create(1.5,1-0.1,1-0.1)
    -- local scaleBack2 = CCScaleTo:create(1.5,1+0.1,1+0.1)
    -- local seq2=CCSequence:createWithTwoActions(scaleto2,scaleBack2)
    -- local repeatRotate2 = CCRepeatForever:create(seq2)
    -- lignt_left:runAction(repeatRotate2)

    local lignt_right = LuaCCSprite:createWithSpriteFrameName("diand_0.png",function()end)
    lignt_right:setAnchorPoint(ccp(0.5,0.5))
    lignt_right:setPosition(G_VisibleSizeWidth*0.5+100,lignt_left:getPositionY())
    self.bgLayer:addChild(lignt_right)

    local fadeOut3=CCTintTo:create(1,150,150,150)
    local fadeIn3=CCTintTo:create(1,255,255,255)
    local seq3=CCSequence:createWithTwoActions(fadeOut3,fadeIn3)
    lignt_right:runAction(CCRepeatForever:create(seq3))

    -- local scaleto3 = CCScaleTo:create(1.5,1-0.1,1-0.1)
    -- local scaleBack3 = CCScaleTo:create(1.5,1+0.1,1+0.1)
    -- local seq3=CCSequence:createWithTwoActions(scaleto3,scaleBack3)
    -- local repeatRotate3 = CCRepeatForever:create(seq3)
    -- lignt_right:runAction(repeatRotate3)

    local effectSp4=CCSprite:createWithSpriteFrameName("dianliu_0.png")
    local dustArr4=CCArray:create()
    for k4=0,14 do
        local nameStr4="dianliu_"..k4..".png"
        local frame4 = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName(nameStr4)
        dustArr4:addObject(frame4)
    end
    local animation4=CCAnimation:createWithSpriteFrames(dustArr4)
    animation4:setDelayPerUnit(0.15)
    local animate4=CCAnimate:create(animation4)
    local repeatForever4=CCRepeatForever:create(animate4)
    effectSp4:runAction(repeatForever4)
    effectSp4:setAnchorPoint(ccp(0.5,0.5))
    effectSp4:setPosition(ccp(G_VisibleSizeWidth*0.5+145,awSy-180))
    -- if vo and (vo.cfg == 16 or vo.cfg == 17) then
    --     effectSp4:setPosition(ccp(G_VisibleSizeWidth*0.5+145,awSy-60))
    -- end
    self.bgLayer:addChild(effectSp4)

    local effectSp5=CCSprite:createWithSpriteFrameName("dianliu_0.png")
    effectSp5:setFlipX(true)
    local dustArr5=CCArray:create()
    for k5=0,14 do
        local nameStr5="dianliu_"..k5..".png"
        local frame5 = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName(nameStr5)
        dustArr5:addObject(frame5)
    end
    local animation5=CCAnimation:createWithSpriteFrames(dustArr5)
    animation5:setDelayPerUnit(0.15)
    local animate5=CCAnimate:create(animation5)
    local repeatForever5=CCRepeatForever:create(animate5)
    effectSp5:runAction(repeatForever5)
    effectSp5:setAnchorPoint(ccp(0.5,0.5))
    effectSp5:setPosition(ccp(G_VisibleSizeWidth*0.5-140,effectSp4:getPositionY()))
    self.bgLayer:addChild(effectSp5)

    local mvTo6=CCMoveTo:create(1,ccp(G_VisibleSizeWidth*0.5,awSy+20))
    local mvBack6=CCMoveTo:create(1,ccp(G_VisibleSizeWidth*0.5,awSy+40))
    -- if vo and (vo.cfg == 16 or vo.cfg == 17) then
    --     mvTo6=CCMoveTo:create(1,ccp(G_VisibleSizeWidth*0.5,awSy+140))
    --     mvBack6=CCMoveTo:create(1,ccp(G_VisibleSizeWidth*0.5,awSy+160))
    -- end
    local seq6=CCSequence:createWithTwoActions(mvTo6,mvBack6)
    self.awSp:runAction(CCRepeatForever:create(seq6))
end

function acWqyfTab1:updateUI()
	local acVo = acWqyfVoApi:getAcVo()
	if acVo ~= nil then
		if activityVoApi:isStart(acVo) == false then -- 活动突然结束了并且当前板子还打开着，就要关闭板子
		  if self ~= nil then
		    self:close()
		  end
		else
		  self:checkCost()
		end
	end
end

function acWqyfTab1:getWeaponLbColorByCfg(wID)
    local weaponCfg = alienWeaponCfg.weaponList[wID]
    color = weaponCfg.color
    if color==2 then
        return G_ColorEquipGreen
    elseif color==3 then
        return G_ColorEquipBlue
    elseif color==4 then
        return G_ColorEquipPurple
    elseif color==5 then
        return G_ColorEquipOrange
    end
    return G_ColorWhite
end

function acWqyfTab1:dispose()
    if self.awSp then
        self.awSp:stopAllActions()
    end
    self.bgLayer:removeFromParentAndCleanup(true)
    self.bgLayer=nil
end

