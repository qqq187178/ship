acYunShiYeLianTab1=commonDialog:new()

function acYunShiYeLianTab1:new()
	local nc={}
    setmetatable(nc, self)
	self.__index=self

	return nc
end	

function acYunShiYeLianTab1:init(layerNum,parent)
    self.bgLayer=CCLayer:create()
    self.layerNum=layerNum
    self.parent=parent

    self:initShenHe()
    self:initTableView()
    return self.bgLayer
end

function acYunShiYeLianTab1:updateUI()
	local acVo = acYunShiYeLianVoApi:getAcVo()
	if acVo ~= nil then
		if activityVoApi:isStart(acVo) == false then -- 活动突然结束了并且当前板子还打开着，就要关闭板子
		  if self ~= nil then
		    self:close()
		  end
		else
		  self:refresh()
		end
	end
end

function acYunShiYeLianTab1:dispose()
    self.bgLayer:removeFromParentAndCleanup(true)
    self.bgLayer=nil
end

function acYunShiYeLianTab1:initTableView()
	CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
	CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
	local spriteIcon = CCScale9Sprite:create("public/acyunshiyelian/acyunshiyelian_bkg.jpg",CCRect(0,0,601,685),CCRect(1, 93, 1, 1))
	CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
	CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
	
	spriteIcon:setContentSize(CCSizeMake(G_VisibleSizeWidth-40,G_VisibleSizeHeight-182))
	spriteIcon:setAnchorPoint(ccp(0.5,0));
	spriteIcon:setPosition(G_VisibleSizeWidth*0.5,20)
	self.bgLayer:addChild(spriteIcon)

	local rewardBg = LuaCCScale9Sprite:createWithSpriteFrameName("acTopBkg.png",CCRect(20, 20, 2, 2),function()end)
    rewardBg:setContentSize(CCSizeMake(G_VisibleSizeWidth-60,150))
    rewardBg:setPosition(ccp(G_VisibleSizeWidth*0.5,G_VisibleSizeHeight-170))
    rewardBg:setAnchorPoint(ccp(0.5,1))
    self.bgLayer:addChild(rewardBg)
    
    local bkgW = rewardBg:getContentSize().width
    local bkgH = rewardBg:getContentSize().height

    local function touch(tag,object)
        if G_checkClickEnable()==false then
            do
                return
            end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
            PlayEffect(audioCfg.mouseClick)
            -- local tabStr={};
            local tabColor ={};
            local td=smallDialog:new()
            
            local dialog=td:init("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),nil,true,true,self.layerNum+1,self.tabStr,25,{nil,G_ColorRed,nil,nil,nil,nil},nil,nil,true)
            sceneGame:addChild(dialog,self.layerNum+1)
        end
    end
    local menuItemDesc=GetButtonItem("BtnInfor.png","BtnInfor_Down.png","BtnInfor_Down.png",touch,nil,nil,0)
    menuItemDesc:setAnchorPoint(ccp(1,1))
    -- menuItemDesc:setScale(0.8)
    local menuDesc=CCMenu:createWithItem(menuItemDesc)
    menuDesc:setTouchPriority(-(self.layerNum-1)*20-5)
    menuDesc:setPosition(ccp(bkgW-10, bkgH-10))
    rewardBg:addChild(menuDesc)
  
    local acLabel = GetTTFLabel(getlocal("activity_timeLabel"),25)
    acLabel:setAnchorPoint(ccp(0.5,1))
    acLabel:setPosition(ccp(bkgW*0.5, bkgH-10))
    rewardBg:addChild(acLabel)
    acLabel:setColor(G_ColorGreen)

    local acVo = acYunShiYeLianVoApi:getAcVo()
    local timeStr=activityVoApi:getActivityTimeStr(acVo.st,acVo.acEt)
    local messageLabel=GetTTFLabel(timeStr,25)
    messageLabel:setAnchorPoint(ccp(0.5,1))
    messageLabel:setPosition(ccp(bkgW*0.5, bkgH-40))
    rewardBg:addChild(messageLabel)

    local upLb=getlocal("activity_yunshiyelian_tab1_desc")
    local desTv, desLabel = G_LabelTableView(CCSizeMake(bkgW-80, 60),upLb,25)
    rewardBg:addChild(desTv)
    desTv:setPosition(ccp(40,bkgH-130))
    desTv:setTableViewTouchPriority(-(self.layerNum-1)*20-4)
    desTv:setMaxDisToBottomOrTop(120)

	local centerSp = CCSprite:createWithSpriteFrameName("acysyl_img4.png");
	centerSp:setAnchorPoint(ccp(0.5,0));
	centerSp:setPosition(G_VisibleSizeWidth*0.5,300)
	self.bgLayer:addChild(centerSp,3)
	local up=CCMoveBy:create(3,CCPointMake(0,30))
    local down=CCMoveBy:create(3,CCPointMake(0,-30))
    local seq=CCSequence:createWithTwoActions(up,down)
    centerSp:runAction(CCRepeatForever:create(seq))
    self.centerSp = centerSp

	local leftSuiSp = CCSprite:createWithSpriteFrameName("acysyl_img1.png");
	leftSuiSp:setFlipX(true)
	leftSuiSp:setAnchorPoint(ccp(0,0));
	leftSuiSp:setPosition(20,350)
	self.bgLayer:addChild(leftSuiSp)
	local up=CCMoveBy:create(5,CCPointMake(0,50))
    local down=CCMoveBy:create(5,CCPointMake(0,-50))
    local seq=CCSequence:createWithTwoActions(up,down)
    leftSuiSp:runAction(CCRepeatForever:create(seq))

	local rightSuiSp = CCSprite:createWithSpriteFrameName("acysyl_img1.png");
	rightSuiSp:setAnchorPoint(ccp(0,0));
	rightSuiSp:setPosition(G_VisibleSizeWidth-rightSuiSp:getContentSize().width-20,350)
	self.bgLayer:addChild(rightSuiSp)
	local up=CCMoveBy:create(5,CCPointMake(0,50))
    local down=CCMoveBy:create(5,CCPointMake(0,-50))
    local seq=CCSequence:createWithTwoActions(up,down)
    rightSuiSp:runAction(CCRepeatForever:create(seq))

    local leftHandSp = CCSprite:createWithSpriteFrameName("acysyl_img3.png");
	leftHandSp:setFlipX(true)
	leftHandSp:setAnchorPoint(ccp(0,0));
	self.bgLayer:addChild(leftHandSp)
	self.leftHandSp=leftHandSp

	local rightHandSp = CCSprite:createWithSpriteFrameName("acysyl_img3.png");
	rightHandSp:setAnchorPoint(ccp(0,0));
	self.bgLayer:addChild(rightHandSp)
	self.rightHandSp = rightHandSp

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
	        cost = acYunShiYeLianVoApi:getCostOne()
	        num = 1
        elseif tag==2 then
        	cost = acYunShiYeLianVoApi:getCostTen()
        	num=10
        else
        	cost=0
        	num=0
        end
		if cost>playerVoApi:getGems() then
			GemsNotEnoughDialog(nil,nil,cost-playerVoApi:getGems(),self.layerNum+1,cost,nil)
			return
		end

		local function getRawardCallback(fn,data)
			local ret,sData = base:checkServerData(data)
			if ret==true then
				if sData and sData.data and sData.data.yunshiyelian then
					acYunShiYeLianVoApi:updata(sData.data.yunshiyelian)
				end
				
        		local playerGem=playerVoApi:getGems()
				playerVoApi:setGems(playerGem-cost)

				if sData and sData.data and sData.data.report then
					local report = sData.data.report
					local reward = {}
					--G_dayin(report)
                    for k,v in pairs(report) do
                        local item = FormatItem(v)
                        --G_dayin(item)
                        table.insert(reward,item[1])
                        G_addPlayerAward(item[1].type,item[1].key,item[1].id,item[1].num,true)
                    end


             --    sData.data.yunshiyelian={}
            	-- sData.data.yunshiyelian.hReward={{p={p965=1}}}
                    self.bottomStr=""
                    if base.harmonyversion==1 and sData.data.yunshiyelian and sData.data.yunshiyelian.hReward then
                        local rd=FormatItem(sData.data.yunshiyelian.hReward[1])[1]
                        G_addPlayerAward(rd.type,rd.key,rd.id,rd.num,nil,true)
                        self.bottomStr=getlocal("sh_activity_equipSearch_buy_award",{rd.name,rd.num})
                    end
                    
                    if tag==1 or tag==3 then
                    	if self.freeItem then
							self.freeItem:setEnabled(false)
						end
						if self.btnItem1 then
							self.btnItem1:setEnabled(false)
						end
						if self.btnItem2 then
							self.btnItem2:setEnabled(false)
						end
						self:playEffect_hand(reward[1])
					else
						self:showTenSearch(reward)
					end
				end
			end
		end

	    local isFree = acYunShiYeLianVoApi:isFree()
	    if isFree==false then
	    	isFree = nil
	    end
	    socketHelper:acYunShiYeLian("rand",isFree,num,nil,getRawardCallback)
    end

    local btnItem1=GetButtonItem("BtnCancleSmall.png","BtnCancleSmall_Down.png","BtnCancleSmall.png",btnClick,1,self.btnLab1,25)
	btnItem1:setAnchorPoint(ccp(0.5,0))
	self.btnItem1=btnItem1
	local btn1=CCMenu:createWithItem(btnItem1);
	btn1:setTouchPriority(-(self.layerNum-1)*20-4);
	btn1:setPosition(ccp(G_VisibleSizeWidth/2-150,30))
	self.bgLayer:addChild(btn1)

	local goldIconAddH=18
	local cost1=acYunShiYeLianVoApi:getCostOne()
	local goldIcon1 = CCSprite:createWithSpriteFrameName("IconGold.png")
	goldIcon1:setAnchorPoint(ccp(0,0.5))
	goldIcon1:setPosition(btnItem1:getContentSize().width/2+10,btnItem1:getContentSize().height+goldIconAddH)
	btnItem1:addChild(goldIcon1)

	local costLb1 = GetTTFLabel(cost1, 25)
	costLb1:setAnchorPoint(ccp(1,0.5))
	costLb1:setPosition(ccp(btnItem1:getContentSize().width/2,btnItem1:getContentSize().height+goldIconAddH))
	btnItem1:addChild(costLb1)
	self.costLb1=costLb1

	local btnItem2=GetButtonItem("BtnCancleSmall.png","BtnCancleSmall_Down.png","BtnCancleSmall.png",btnClick,2,self.btnLab2,25)
	btnItem2:setAnchorPoint(ccp(0.5,0))
	self.btnItem2=btnItem2
	local btn2=CCMenu:createWithItem(btnItem2);
	btn2:setTouchPriority(-(self.layerNum-1)*20-4);
	btn2:setPosition(ccp(G_VisibleSizeWidth/2+150,30))
	self.bgLayer:addChild(btn2)

	local cost2=acYunShiYeLianVoApi:getCostTen()
	local goldIcon2 = CCSprite:createWithSpriteFrameName("IconGold.png")
	goldIcon2:setAnchorPoint(ccp(0,0.5))
	goldIcon2:setPosition(btnItem2:getContentSize().width/2+15,btnItem2:getContentSize().height+goldIconAddH)
	btnItem2:addChild(goldIcon2)

	local costLb2 = GetTTFLabel(cost2, 25)
	costLb2:setAnchorPoint(ccp(1,0.5))
	costLb2:setPosition(ccp(btnItem2:getContentSize().width/2+5,btnItem2:getContentSize().height+goldIconAddH))
	btnItem2:addChild(costLb2)
	self.costLb2=costLb2

	local freeItem=GetButtonItem("BtnCancleSmall.png","BtnCancleSmall_Down.png","BtnCancleSmall.png",btnClick,3,getlocal("activity_equipSearch_free_btn"),25)
	freeItem:setAnchorPoint(ccp(0.5,0))
	self.freeItem=freeItem
	local freeBtn=CCMenu:createWithItem(freeItem);
	freeBtn:setTouchPriority(-(self.layerNum-1)*20-4);
	freeBtn:setPosition(ccp(G_VisibleSizeWidth/2-150,30))
	self.bgLayer:addChild(freeBtn)

	self.leftLight=CCSprite:createWithSpriteFrameName("acysyl_light1.png")
    self.leftLight:setAnchorPoint(ccp(1,0.5))
    self.leftLight:setPosition(ccp(G_VisibleSizeWidth*0.5,420))
    self.bgLayer:addChild(self.leftLight)
    self.leftLight:setVisible(false)

    self.rightLight=CCSprite:createWithSpriteFrameName("acysyl_light1.png")
    self.rightLight:setAnchorPoint(ccp(0,0.5))
    self.rightLight:setPosition(ccp(G_VisibleSizeWidth*0.5,420))
    self.bgLayer:addChild(self.rightLight)
    self.rightLight:setVisible(false)

    self.leftLightDot=CCSprite:createWithSpriteFrameName("acysyl_light_dot1.png")
    self.leftLightDot:setAnchorPoint(ccp(0.5,0.5))
    self.leftLightDot:setPosition(ccp(G_VisibleSizeWidth*0.5-135,445))
    self.bgLayer:addChild(self.leftLightDot)
    self.leftLightDot:setVisible(false)

    self.rightLightDot=CCSprite:createWithSpriteFrameName("acysyl_light_dot1.png")
    self.rightLightDot:setAnchorPoint(ccp(0.5,0.5))
    self.rightLightDot:setPosition(ccp(G_VisibleSizeWidth*0.5+135,445))
    self.bgLayer:addChild(self.rightLightDot)
    self.rightLightDot:setVisible(false)

    self.centerLight=CCSprite:createWithSpriteFrameName("acysyl_be1.png")
    self.centerLight:setAnchorPoint(ccp(0.5,0.5))
    self.centerLight:setPosition(ccp(centerSp:getContentSize().width*0.5,centerSp:getContentSize().width*0.5))
    centerSp:addChild(self.centerLight)
    self.centerLight:setVisible(false)

    -- local scale = 0.7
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
        local bigRewardsCfg=acYunShiYeLianVoApi:getShowAward()
        local award = FormatItem(bigRewardsCfg,nil, true)
        local sd=acNationalDayAwardDialog:new()
        sd:init(true,true,self.layerNum+1,getlocal("super_weapon_challenge_reward_preview"),"TankInforPanel.png",CCSizeMake(600,800),CCRect(130, 50, 1, 1),award)
    end

    -- local awardBtn=GetButtonItem("olympic_worldBtnadd.png","olympic_worldBtnadd.png","olympic_worldBtnadd.png",touchReward,nil,getlocal("BossBattle_lookReward"),25,11)
    local awardBtn=GetButtonItem("acysyl_img7.png","acysyl_img7.png","acysyl_img7.png",touchReward,nil,"",25,11)
    -- awardBtn:setScale(scale)
    awardBtn:setAnchorPoint(ccp(1,0))
    local awardMenu=CCMenu:createWithItem(awardBtn)
    awardMenu:setTouchPriority(-(self.layerNum-1)*20-4)
    awardMenu:setPosition(ccp(G_VisibleSizeWidth-40,300))
    self.bgLayer:addChild(awardMenu)

    local lastLb=GetTTFLabel(getlocal("super_weapon_challenge_reward_preview"),20)
    lastLb:setAnchorPoint(ccp(0.5,0))
    lastLb:setPosition(ccp(awardMenu:getPositionX()-awardBtn:getContentSize().width*0.5,awardMenu:getPositionY()-20))
    self.bgLayer:addChild(lastLb)
    lastLb:setColor(ccc3(12,255,0))

    local function callRequest()
    	 -- 添加抽奖记录
	    local function callback(fn,data)
	        local ret,sData = base:checkServerData(data)
			if ret==true then
				if sData and sData.data and sData.data.yunshiyelian then
					acYunShiYeLianVoApi:updata(sData.data.yunshiyelian)
				end
	        	local function showNoRecord()
		            smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("activity_huoxianmingjiang_log_tip0"),30)
		        end
		        local log = acYunShiYeLianVoApi:getLog()
		        if log==nil or log[1]==nil then
		            showNoRecord()
		            do return end
		        end

		        local record={}
		        for k,v in pairs(log) do
		        	local ad = v[1][1]
		            reward=FormatItem(ad)
		            local color = {G_ColorWhite}
		            local titleS = getlocal("activity_refitplan_chou_one")
		            if v[1] and SizeOfTable(v[1])>2 then
		            	reward={}
		            	titleS = getlocal("activity_refitplan_chou_ten")
		            	for m,n in pairs(v[1]) do
		            		table.insert(reward,FormatItem(n)[1])
		            	end
		            end
		            table.insert(record,{award=reward,desc=titleS,time=v[2],colorTb=color})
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
		        acMingjiangpeiyangSmallDialog:showRewardsRecordDialog("TankInforPanel.png",CCSizeMake(550,G_VisibleSizeHeight-300),CCRect(130, 50, 1, 1),getlocal("activity_customLottery_RewardRecode"),record,false,self.layerNum+1,confirmHandler,true,20)
	        end
	    end
    	socketHelper:acYunShiYeLian("getlog",nil,nil,nil,callback)
    end

    local heroInfoItem = GetButtonItem("acysyl_img6.png","acysyl_img6.png","acysyl_img6.png",callRequest,11,nil,nil)
    -- heroInfoItem:setScale(scale)
    heroInfoItem:setAnchorPoint(ccp(0,0))
    local heroMenu = CCMenu:createWithItem(heroInfoItem)
    heroMenu:setPosition(ccp(40,awardMenu:getPositionY()))
    heroMenu:setTouchPriority(-(self.layerNum-1)*20-4)
    self.bgLayer:addChild(heroMenu)

    local lastLb2=GetTTFLabel(getlocal("activity_customLottery_RewardRecode"),20)
    lastLb2:setAnchorPoint(ccp(0.5,0))
    lastLb2:setPosition(ccp(heroMenu:getPositionX()+heroInfoItem:getContentSize().width*0.5,heroMenu:getPositionY()-20))
    self.bgLayer:addChild(lastLb2)
    lastLb2:setColor(ccc3(12,255,0))

    self:refresh()
end

function acYunShiYeLianTab1:showOneSearch(item)
	local function tfun()
		self.bgLayer:stopAllActions()
		if self.touchBkgSp and self.touchBkgSp.removeFromParentAndCleanup then
			self.touchBkgSp:removeFromParentAndCleanup(true)
			self.touchBkgSp=nil
		end

		if self.p1 and self.p1.removeFromParentAndCleanup then
            self.p1:removeFromParentAndCleanup(true)
            self.p1 = nil
        end
        if self.p2 and self.p2.removeFromParentAndCleanup then
            self.p2:removeFromParentAndCleanup(true)
            self.p2 = nil
        end

		self:showOneAward(item)
	end
	local touchBkgSp = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10, 10, 1, 1),tfun)
	touchBkgSp:setTouchPriority(-(self.layerNum-1)*20-11)
	local rect=CCSizeMake(G_VisibleSizeWidth,G_VisibleSizeHeight)
	touchBkgSp:setContentSize(rect)
	touchBkgSp:setOpacity(0)
	touchBkgSp:setAnchorPoint(ccp(0,0))
	touchBkgSp:setPosition(ccp(0,0))
	self.touchBkgSp = touchBkgSp
	self.bgLayer:addChild(touchBkgSp,10)

	local p1 = CCParticleSystemQuad:create("public/acyunshiyelian/alienmine.plist")
	p1:setPositionType(kCCPositionTypeGrouped)
	p1:setAnchorPoint(ccp(0.5,0.5))
	p1:setPosition(ccp(self.centerSp:getContentSize().width*0.5,self.centerSp:getContentSize().width*0.5))
    -- p1:setAutoRemoveOnFinish(true) -- 自动移除
	self.centerSp:addChild(p1,2)
	self.p1 = p1

    local function callfun1()
    	local p2 = CCParticleSystemQuad:create("public/acyunshiyelian/alienminestarblow.plist")
		p2:setPositionType(kCCPositionTypeGrouped)
		p2:setAnchorPoint(ccp(0.5,0.5))
		p2:setPosition(ccp(self.centerSp:getContentSize().width*0.5,self.centerSp:getContentSize().width*0.5))
        -- p2:setAutoRemoveOnFinish(true) -- 自动移除
		self.centerSp:addChild(p2,2)
		self.p2 = p2

	    local function callfun2()
	    	touchBkgSp:stopAllActions()
	    	if touchBkgSp and touchBkgSp.removeFromParentAndCleanup then
				touchBkgSp:removeFromParentAndCleanup(true)
				touchBkgSp=nil
			end
			self:showOneAward(item)
	    end
	 	local acArr2 = CCArray:create()
	    local callBackFun2 = CCCallFunc:create(callfun2)
	    local delayTime2 = CCDelayTime:create(0.3)
	    acArr2:addObject(delayTime2)
	    acArr2:addObject(callBackFun2)
	    local seq2 = CCSequence:create(acArr2)
	    touchBkgSp:runAction(seq2)
    end
    local acArr = CCArray:create()
    local callBackFun1 = CCCallFunc:create(callfun1)
    local delayTime1 = CCDelayTime:create(1)
    acArr:addObject(delayTime1)
    acArr:addObject(callBackFun1)
    local seq = CCSequence:create(acArr)
    self.bgLayer:runAction(seq)
end

function acYunShiYeLianTab1:showOneAward(item)

	local type = 3
	local layerNum = self.layerNum+1

	self:isAddHuangguang(item.key,item.num)
	local oneBkg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10, 10, 1, 1),function()end)
	oneBkg:setTouchPriority(-(self.layerNum-1)*20-9)
	local rect=CCSizeMake(G_VisibleSizeWidth,G_VisibleSizeHeight)
	oneBkg:setContentSize(rect)
	oneBkg:setOpacity(250)
	oneBkg:setAnchorPoint(ccp(0,0))
	oneBkg:setPosition(ccp(0,0))
	self.bgLayer:addChild(oneBkg,10)
	oneBkg:setPosition(ccp(0,0))

	local touchPos = ccp(G_VisibleSizeWidth*0.5,G_VisibleSizeHeight*0.5)

    local function callback2()
        local mIcon,scale
        mIcon,scale=G_getItemIcon(item,100,true,layerNum)

        if mIcon then
        	mIcon:setTouchPriority(-(self.layerNum-1)*20-3)
        	local numLb = GetTTFLabel("x" .. item.num,25)
			mIcon:addChild(numLb)
			numLb:setAnchorPoint(ccp(1,0))
			numLb:setPosition(mIcon:getContentSize().width-5,5)
			numLb:setVisible(false)
			numLb:setTag(1)

            local function callback3()
	           --[[local particleName = "public/superEquip/superEquipGetyellow.plist"
                local starParticleS = CCParticleSystemQuad:create(particleName)
	            starParticleS:setAnchorPoint(ccp(0.5,0.5))
	            starParticleS:setPosition(touchPos)
	            starParticleS:setScale(2)
	            oneBkg:addChild(starParticleS,5)--]]

                local descStr=""
                local nameStr=item.name or ""
                if item.type=="h" and item.eType=="h" then
                else
                    nameStr=nameStr.."x"..item.num
                end
                if type==1 then
                    descStr=getlocal("getNewHeroDesc")
                elseif type==2 then
                    descStr=getlocal("getNewSoulDesc")
                else
                    descStr=getlocal("activity_chunjiepansheng_getReward") .. ":"
                end
                local lb=GetTTFLabelWrap(descStr,30,CCSizeMake(500,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
                lb:setPosition(ccp(touchPos.x,touchPos.y+160))
                lb:setColor(G_ColorYellowPro)
                oneBkg:addChild(lb,11)

                if self.bottomStr and self.bottomStr~="" then
				  local bottomLb = GetTTFLabel(self.bottomStr, 22)
				  bottomLb:setColor(G_ColorEquipBlue)
				  bottomLb:setAnchorPoint(ccp(0.5,0.5))
				  bottomLb:setPosition(ccp(touchPos.x,touchPos.y+160-30))
				  oneBkg:addChild(bottomLb)
				end

                local gsize = 30
		        if G_getCurChoseLanguage()~="cn" and G_getCurChoseLanguage()~="tw" then
		            gsize = 25
		        end
                local nameLb=GetTTFLabel(nameStr,gsize)
                nameLb:setPosition(ccp(touchPos.x,touchPos.y-220))
                nameLb:setColor(G_ColorYellowPro)
                oneBkg:addChild(nameLb,11)

                if addSoulNum and addSoulNum>0 then
                    local hid
                    if item.type=="h" then
                        if item.eType=="h" then
                            hid=item.key
                        elseif item.eType=="s" then
                            hid=heroCfg.soul2hero[item.key]
                        end
                    end
                    local existStr=""
                    if hid and heroVoApi:getIsHonored(hid)==true and heroVoApi:heroHonorIsOpen()==true then
                        existStr=getlocal("hero_honor_recruit_honored_hero",{addSoulNum})
                    elseif type==1 and heroIsExist==true then
                        if newProductOrder then
                            existStr=getlocal("hero_breakthrough_desc",{newProductOrder})
                        else
                            existStr=getlocal("alreadyHasDesc",{addSoulNum})
                        end
                    end
                    if existStr and existStr~="" then
                        local existLb=GetTTFLabelWrap(existStr,25,CCSizeMake(500,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
                        existLb:setPosition(ccp(touchPos.x,150))
                        existLb:setColor(G_ColorYellowPro)
                        oneBkg:addChild(existLb,11)
                    end
                end
                if score and score~="" then
                    local scoreLb=GetTTFLabelWrap(getlocal("serverwar_get_point")..score,28,CCSizeMake(500,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
                    scoreLb:setPosition(ccp(320,350))
                    scoreLb:setColor(G_ColorYellowPro)
                    oneBkg:addChild(scoreLb,777)
                end
                local function ok( ... )
                	--starParticleS:removeFromParentAndCleanup(true)
                	--starParticleS=nil
                	oneBkg:removeFromParentAndCleanup(true)
       				-- oneBkg=nil
                    self:playEnd()
                end

                local okItem=GetButtonItem("BtnOkSmall.png","BtnOkSmall_Down.png","BtnOkSmall.png",ok,nil,getlocal("confirm"),25,100)
                local okBtn=CCMenu:createWithItem(okItem)
                okBtn:setTouchPriority(-(layerNum)*20-2)
                okBtn:setAnchorPoint(ccp(0.5,0.5))
                okBtn:setPosition(ccp(oneBkg:getContentSize().width/2,100))
                oneBkg:addChild(okBtn,11)
                local okLabel = tolua.cast(okItem:getChildByTag(100),"CCLabelTTF")
                okLabel:setPosition(ccp(okItem:getContentSize().width/2,okItem:getContentSize().height/2 + 5))

            end
            mIcon:setScale(0)
            mIcon:setPosition(ccp(G_VisibleSizeWidth/2,G_VisibleSizeHeight/2))
            oneBkg:addChild(mIcon,11)
            local ccScaleTo = CCScaleTo:create(0.6,150/mIcon:getContentSize().width)
            local ccScaleTo1 = CCScaleTo:create(0.1,(150+100)/mIcon:getContentSize().width)
            local ccScaleTo2 = CCScaleTo:create(0.1,150/mIcon:getContentSize().width)
            local callFunc3=CCCallFunc:create(callback3)
            local acArr=CCArray:create()
            acArr:addObject(ccScaleTo)
            acArr:addObject(ccScaleTo1)
            acArr:addObject(ccScaleTo2)
            acArr:addObject(callFunc3)
            local seq=CCSequence:create(acArr)
            mIcon:runAction(seq)
        end
    end
    callback2()
	-- local callFunc1=CCCallFunc:create(callback1)
    -- local callFunc2=CCCallFunc:create(callback2)

    -- local delay=CCDelayTime:create(0.2)
    -- local acArr=CCArray:create()
    -- acArr:addObject(delay)
    -- acArr:addObject(callFunc1)
    -- acArr:addObject(callFunc2)
    -- local seq=CCSequence:create(acArr)
    -- self.bgLayer:runAction(seq)
end

function acYunShiYeLianTab1:showTenSearch(reward)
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

function acYunShiYeLianTab1:runTenAction(reward,tenBkg)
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
        local time = (k-1)*0.7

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
        self:refresh()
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

function acYunShiYeLianTab1:isAddHuangguang(key,num)
	local flickReward=acYunShiYeLianVoApi:getFlickReward()
	flickItem = FormatItem(flickReward)
    for k,v in pairs(flickItem) do
		if v.key==key and v.num==num then
			-- local message={key="activity_pjjnh_chatSystemMessage",param={playerVoApi:getPlayerName(),getlocal("activity_pjjnh_title"),v.name .. "*" .. v.num}}
	  --         chatVoApi:sendSystemMessage(message)
          return true
		end
    end
    return false
end

function acYunShiYeLianTab1:refresh()
	self:checkCost()
	self.leftHandSp:setPosition(-120,500)
	self.rightHandSp:setPosition(G_VisibleSizeWidth-self.rightHandSp:getContentSize().width+120,500)
end

function acYunShiYeLianTab1:playEffect_hand(item)
	local moveTo = CCMoveTo:create(0.3,ccp(-80,400))
	local acArr = CCArray:create()
    acArr:addObject(moveTo)
    local seq = CCSequence:create(acArr)
    self.leftHandSp:runAction(seq)

    local function showStarAniFunc()
    	self:playLight()
    end

    local moveTo = CCMoveTo:create(0.3,ccp(G_VisibleSizeWidth-self.rightHandSp:getContentSize().width+80,400))
    local showStarCallBack = CCCallFunc:create(showStarAniFunc)
    -- local delayTime = CCDelayTime:create(0.5)
	local acArr = CCArray:create()
    acArr:addObject(moveTo)
    -- acArr:addObject(delayTime)
    acArr:addObject(showStarCallBack)
    local seq = CCSequence:create(acArr)
    self.rightHandSp:runAction(seq)


    local function showStarAniFunc2()
    	self:showOneSearch(item)
    end
    local delayTime = CCDelayTime:create(0.2)
    local showStarCallBack2 = CCCallFunc:create(showStarAniFunc2)
	local acArr = CCArray:create()
    acArr:addObject(delayTime)
    acArr:addObject(showStarCallBack2)
    local seq = CCSequence:create(acArr)
    self.leftHandSp:runAction(seq)
end

function acYunShiYeLianTab1:checkCost()
	local goldNum1=acYunShiYeLianVoApi:getCostOne()
	local goldNum2=acYunShiYeLianVoApi:getCostTen()
	local haveCost = playerVoApi:getGems()
	if acYunShiYeLianVoApi:isFree()==true then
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

function acYunShiYeLianTab1:playEnd()
	self.leftLight:stopAllActions()
	self.rightLight:stopAllActions()
	self.leftLightDot:stopAllActions()
	self.rightLightDot:stopAllActions()
	self.centerLight:stopAllActions()

	self.leftLight:setVisible(false)
	self.rightLight:setVisible(false)
	self.leftLightDot:setVisible(false)
	self.rightLightDot:setVisible(false)
	self.centerLight:setVisible(false)

	self:refresh()
end

--闪电
function acYunShiYeLianTab1:playLight()
	self.leftLight:setVisible(true)
	self.rightLight:setVisible(true)
	self.leftLightDot:setVisible(true)
	self.rightLightDot:setVisible(true)
	self.centerLight:setVisible(true)

    local pzArr1=CCArray:create()
    local pzArr2=CCArray:create()
    for kk=1,5 do
        local nameStr="acysyl_light"..kk..".png"
        local frame = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName(nameStr)
        pzArr1:addObject(frame)
        pzArr2:addObject(frame)
    end
    local animation=CCAnimation:createWithSpriteFrames(pzArr1)
    animation:setDelayPerUnit(0.05)
    local animate=CCAnimate:create(animation)
    local repeatForever=CCRepeatForever:create(animate)
    self.leftLight:runAction(repeatForever)

    local animation2=CCAnimation:createWithSpriteFrames(pzArr2)
    animation2:setDelayPerUnit(0.05)
    local animate2=CCAnimate:create(animation2)
    local repeatForever2=CCRepeatForever:create(animate2)
    self.rightLight:runAction(repeatForever2)

    local pzArr1=CCArray:create()
    local pzArr2=CCArray:create()
    for kk=1,4 do
        local nameStr="acysyl_light_dot"..kk..".png"
        local frame = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName(nameStr)
        pzArr1:addObject(frame)
        pzArr2:addObject(frame)
    end
    local animation=CCAnimation:createWithSpriteFrames(pzArr1)
    animation:setDelayPerUnit(0.05)
    local animate=CCAnimate:create(animation)
    local repeatForever=CCRepeatForever:create(animate)
    self.leftLightDot:runAction(repeatForever)

    local animation2=CCAnimation:createWithSpriteFrames(pzArr2)
    animation2:setDelayPerUnit(0.05)
    local animate2=CCAnimate:create(animation2)
    local repeatForever2=CCRepeatForever:create(animate2)
    self.rightLightDot:runAction(repeatForever2)

    local pzArr1=CCArray:create()
    for kk=1,4 do
        local nameStr="acysyl_be"..kk..".png"
        local frame = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName(nameStr)
        pzArr1:addObject(frame)
    end
    local animation=CCAnimation:createWithSpriteFrames(pzArr1)
    animation:setDelayPerUnit(0.07)
    local animate=CCAnimate:create(animation)
    local repeatForever=CCRepeatForever:create(animate)
    self.centerLight:runAction(repeatForever)
end

function acYunShiYeLianTab1:initShenHe()
    if base.harmonyversion==1 then
    local rewardData = G_getShenHeAward(acYunShiYeLianVoApi.name)
        local reward = FormatItem(rewardData)[1]
        self.btnLab1=getlocal("sh_activity_equipSearch_once_btn")
        self.btnLab2=getlocal("sh_activity_equipSearch_ten_btn")
        self.shenheLb=getlocal("sh_active_ysyl_shenHeDesc",{reward.name})

        local shenHedescLb=GetTTFLabel(self.shenheLb,25)
        shenHedescLb:setAnchorPoint(ccp(0.5,0))
        shenHedescLb:setPosition(ccp(G_VisibleSizeWidth*0.5,135))
        shenHedescLb:setColor(G_ColorYellowPro)
        self.bgLayer:addChild(shenHedescLb,10)
        self.tabStr = {"\n",getlocal("sh_activity_yunshiyelian_info5"),"\n",getlocal("sh_activity_yunshiyelian_info4"),"\n",getlocal("sh_activity_yunshiyelian_info3"),getlocal("sh_activity_yunshiyelian_info2",{reward.name}),getlocal("sh_activity_yunshiyelian_info1",{reward.name}),"\n"}
    else
        self.btnLab1=getlocal("activity_yunshiyelian_btn_lab1")
        self.btnLab2=getlocal("activity_yunshiyelian_btn_lab2")
        self.shenheLb=""
        -- self.againBuyStr=getlocal("train_again")
        self.tabStr = {"\n",getlocal("activity_yunshiyelian_info3"),getlocal("activity_yunshiyelian_info2"),getlocal("activity_yunshiyelian_info1"),"\n"}
    end
end

