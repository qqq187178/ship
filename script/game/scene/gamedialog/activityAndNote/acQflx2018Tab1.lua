acQflx2018DialogTab1={}

function acQflx2018DialogTab1:new()
	local nc={}
	setmetatable(nc,self)
	self.__index=self
	self.bgLayer=nil
	self.layerNum=nil
	self.isToday=nil
	self.fastTickIndex=nil

	self.eIconTb={}
	self.eSpTb={}
	self.eAwTb={}
	self.shipLbTb={}
	self.state=2
	return nc
end

function acQflx2018DialogTab1:init(layerNum)
	self.bgLayer=CCLayer:create()
	self.layerNum=layerNum
	
	self:initShenHe()
	self:initTitle()
	self:initMid2()
	self:initEnd()
	self:refresh()
	return self.bgLayer
end

function acQflx2018DialogTab1:initTitle()
	local function touchDialog()
		if self.state == 1 then
			self:showAward(self.award, self.isBig)
			self:effectEnd()
		end
	end
	self.touchDialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10, 10, 1, 1),touchDialog);
	self.touchDialogBg:setTouchPriority(-(self.layerNum-1)*20-10)
	local rect=CCSizeMake(G_VisibleSizeWidth,G_VisibleSizeHeight)
	self.touchDialogBg:setContentSize(rect)
	self.touchDialogBg:setOpacity(0)
	-- self.touchDialogBg:setIsSallow(false) -- 点击事件透下去
	self.touchDialogBg:setPosition(ccp(10000,1))
	self.bgLayer:addChild(self.touchDialogBg,10)

	local vo=acQflx2018VoApi:getAcVo()
	local titleW = G_VisibleSizeWidth - 20
  
	CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
	CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
	local backSprie =CCSprite:create("public/acQflx2018_bkg.jpg")
	CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
	CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
  
  backSprie:setAnchorPoint(ccp(0.5,1))
  backSprie:setPosition(ccp(G_VisibleSizeWidth/2, G_VisibleSizeHeight - 160))
  self.bgLayer:addChild(backSprie)

  local lineSp1=CCSprite:createWithSpriteFrameName("battle_result_line.png")
	lineSp1:setAnchorPoint(ccp(0.5,0.5))
	lineSp1:setScaleX((G_VisibleSizeWidth-50)/lineSp1:getContentSize().width)
	lineSp1:setPosition(ccp(G_VisibleSizeWidth/2,backSprie:getPositionY()-backSprie:getContentSize().height+2))
	self.bgLayer:addChild(lineSp1,1)

  local titileH = backSprie:getContentSize().height
  local function touch(tag,object) 
    local sd=smallDialog:new()
	local dialogLayer=sd:init("PanelPopup.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),nil,true,true,self.layerNum+1,self.tabStr,25,nil,nil,nil,true)
	sceneGame:addChild(dialogLayer,self.layerNum+1)
  end
  local menuItemDesc=GetButtonItem("ac_common_info.png","ac_common_info_down.png","ac_common_info_down.png",touch,nil,nil,0)
  menuItemDesc:setAnchorPoint(ccp(0.5,0.5))
  menuItemDesc:setScale(0.8)
  local menuDesc=CCMenu:createWithItem(menuItemDesc)
  menuDesc:setTouchPriority(-(self.layerNum-1)*20-5)
  menuDesc:setPosition(ccp(titleW - 60, titileH-30))
  backSprie:addChild(menuDesc,3)
  
  local timeTime = GetTTFLabel(getlocal("activity_timeLabel"),24)
  timeTime:setAnchorPoint(ccp(0.5,1))
  timeTime:setColor(G_ColorYellowPro)
  timeTime:setPosition(ccp(titleW * 0.5, titileH -5))
  backSprie:addChild(timeTime,3)
  local vo = acQflx2018VoApi:getAcVo()
  if vo then
      local timeStr=activityVoApi:getActivityTimeStr(vo.st,vo.acEt)
      local timeLb=GetTTFLabel(timeStr,24)
      timeLb:setAnchorPoint(ccp(0.5,1))
      timeLb:setPosition(titleW * 0.5, titileH - 30)
      backSprie:addChild(timeLb,3)
      timeLb:setColor(G_ColorYellow)
  end

  local desLabel = G_LabelTableView(CCSizeMake(backSprie:getContentSize().width-120,73),self.descStr,24,kCCTextAlignmentLeft)
  desLabel:setTableViewTouchPriority(-(self.layerNum-1)*20-5)
  desLabel:setMaxDisToBottomOrTop(70)
  desLabel:setAnchorPoint(ccp(0,0.5))
  desLabel:setPosition(ccp(10, titileH/2-60))
  backSprie:addChild(desLabel,5)

  -- 添加抽奖记录
    local function callback()
        self:recordHandler()
    end

    local heroInfoItem = GetButtonItem("acdsvr_history.png","acdsvr_history.png","acdsvr_history.png",callback,11,nil,nil)
    heroInfoItem:setAnchorPoint(ccp(0,0))
    heroInfoItem:setScale(0.8)
    local heroMenu = CCMenu:createWithItem(heroInfoItem)
    heroMenu:setPosition(ccp(500,5))
    heroMenu:setTouchPriority(-(self.layerNum-1)*20-3)
    backSprie:addChild(heroMenu)

    -- local lastLb2=GetTTFLabelWrap(getlocal("activity_customLottery_RewardRecode"),20,CCSizeMake(100,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
    -- lastLb2:setAnchorPoint(ccp(0.5,1))
    -- lastLb2:setPosition(ccp(heroMenu:getPositionX()+heroInfoItem:getContentSize().width*0.5-15,heroMenu:getPositionY()))
    -- backSprie:addChild(lastLb2)
    -- lastLb2:setColor(ccc3(12,255,0))
end

function acQflx2018DialogTab1:recordHandler()
    local function callback(fn,data)
        local ret,sData=base:checkServerData(data)
        if ret==true then 
            if sData.data.qflx2018.rlog and #sData.data.qflx2018.rlog==0 then
                smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("activity_huoxianmingjiang_log_tip0"),30)
                do return end
            end

            local record={}
            if sData.data.qflx2018.rlog then
                for k,v in pairs(sData.data.qflx2018.rlog) do
                  if v[4] and v[4]==1 then
                    desc=self.btnLab1
                  else
                    desc=self.btnLab2
                  end
                  -- desc=desc..getlocal("ac_Jewelfactory_lab4",{v[6]})
                  reward={}
                  if v[5] then
                    table.insert(reward,FormatItem(v[5][1])[1])
                end
                  for m,n in pairs(v[1]) do
                      if n.se then
                        n.se2=n.se
                        n.se=nil
                      end
                      table.insert(reward,FormatItem(n)[1])
                  end
                  local colorTb={nil,G_ColorYellowPro,nil}
                  table.insert(record,{award=reward,time=v[2],desc=desc,colorTb=colorTb})
                end
            end
            local function sortFunc(a,b)
                if a and b and a.time and b.time then
                    return tonumber(a.time)>tonumber(b.time)
                end
            end
            table.sort(record,sortFunc)
            local recordCount=SizeOfTable(record)
            if recordCount==0 then
                smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("activity_huoxianmingjiang_log_tip0"),30)
                do return end
            end
            local function confirmHandler()
            end
            require "luascript/script/game/scene/gamedialog/activityAndNote/acMingjiangpeiyangSmallDialog"
            acMingjiangpeiyangSmallDialog:showRewardsRecordDialog("TankInforPanel.png",CCSizeMake(550,G_VisibleSizeHeight-300),CCRect(130, 50, 1, 1),getlocal("activity_customLottery_RewardRecode"),record,false,self.layerNum+1,confirmHandler,true,10)
        end
    end
    socketHelper:Qflx2018(2,nil,callback)
end

function acQflx2018DialogTab1:initMid2()
	local vo=acQflx2018VoApi:getAcVo()
	local addH = -30
	if G_isIphone5()==false and G_isIphoneX() == false then
        addH = 50
    end

	local tankBg = LuaCCSprite:createWithSpriteFrameName("acQflx2018_bkg.png",function()end)
	tankBg:setAnchorPoint(ccp(0.5,1))
	tankBg:setPosition(ccp(G_VisibleSizeWidth*0.5,G_VisibleSizeHeight-350+addH))
	self.bgLayer:addChild(tankBg)
	self.tankBg=tankBg

	if G_isIphone5()==false and G_isIphoneX() == false then
        tankBg:setScale(0.9)
    end

	local bkgW = tankBg:getContentSize().width
	local bkgH = tankBg:getContentSize().height
	local award = FormatItem(vo.reward,nil, true)
	local keyTb={award[1].key,award[2].key,award[3].key,award[4].key,award[5].key,vo.unlock[1],vo.unlock[2],vo.unlock[3]}
	local posTb={{499, 457},{94, 457},{499, 320},{297, 125},{94, 320},{295, 429.5},{123, 154.5},{473, 154.5}}

	local function touchaTank1()
        require "luascript/script/componet/tankInfoDialog"
        local tankId=tonumber(vo.unlock[1]) or tonumber(RemoveFirstChar(vo.unlock[1]))
        tankInfoDialog:create(nil,tankId,self.layerNum+1)
	end

	local function touchaTank2()
        require "luascript/script/componet/tankInfoDialog"
        local tankId=tonumber(vo.unlock[2]) or tonumber(RemoveFirstChar(vo.unlock[2]))
        tankInfoDialog:create(nil,tankId,self.layerNum+1)
	end

	local function touchaTank3()
        require "luascript/script/componet/tankInfoDialog"
        local tankId=tonumber(vo.unlock[3]) or tonumber(RemoveFirstChar(vo.unlock[3]))
        tankInfoDialog:create(nil,tankId,self.layerNum+1)
	end

	local function addShip(sp_bkg,idx)
		local spBkgW=sp_bkg:getContentSize().width
		local spBkgH=sp_bkg:getContentSize().height
		local shipIdStr=vo.unlock[idx-5]
		local tankId=tonumber(shipIdStr) or tonumber(RemoveFirstChar(shipIdStr))
		local tankPic = tankCfg[tankId].iconBig
		local tankSp
		if idx==6 then
			tankSp=LuaCCSprite:createWithSpriteFrameName(tankPic,touchaTank1)
		elseif idx==7 then
			tankSp=LuaCCSprite:createWithSpriteFrameName(tankPic,touchaTank2)
		elseif idx==8 then
			tankSp=LuaCCSprite:createWithSpriteFrameName(tankPic,touchaTank3)
		end
		tankSp:setTouchPriority(-(self.layerNum-1)*20-4)
		tankSp:setAnchorPoint(ccp(0.5,0.5))
		tankSp:setPosition(spBkgW*0.5,spBkgH*0.5)
		tankSp:setScale(0.6)
		sp_bkg:addChild(tankSp,2)

		--播放动画按钮 first
		local function touchAction1(tag,object )
			self:showBattle(vo.report[shipIdStr])
		end 
		local playBtn1 = GetButtonItem("acfnlx_bkg_btn_up.png","acfnlx_bkg_btn_down.png","acfnlx_bkg_btn_down.png",touchAction1,nil,nil,0)
		playBtn1:setAnchorPoint(ccp(0.5,1))
		local playMenu1 = CCMenu:createWithItem(playBtn1)
		playMenu1:setTouchPriority(-(self.layerNum-1)*20-4)
		playMenu1:setPosition(spBkgW*0.5,-10)
		sp_bkg:addChild(playMenu1)

		local tankLb=GetBMLabel("*10",G_FontAlliance,20)
		tankLb:setScale(0.5)
	    sp_bkg:addChild(tankLb,2)
	    tankLb:setAnchorPoint(ccp(1,0))
	    tankLb:setPosition(spBkgW-10,10)
	    table.insert(self.shipLbTb, tankLb)
	end

	local function addReward(sp_bkg,idx)
		local function checkTvScroll()
	        propInfoDialog:create(sceneGame,award[idx],self.layerNum+1,nil,nil,nil,nil,nil,nil,true)
	        return false
	    end
		local icon,iconScale = G_getItemIcon(award[idx],80,true,self.layerNum+1,checkTvScroll)
		icon:setTouchPriority(-(self.layerNum-1)*20-3)
		sp_bkg:addChild(icon)
		icon:setAnchorPoint(ccp(0.5,0.5))
		icon:setPosition(sp_bkg:getContentSize().width*0.5,sp_bkg:getContentSize().height*0.5)
	end

	for ii=1,8 do
		local sp_bkg
		local sp_quan
		if ii==6 or ii==7 or ii==8 then
			sp_bkg = LuaCCSprite:createWithSpriteFrameName("acQflx2018_shipBkg"..(ii-5)..".png",function()end)
			sp_quan = LuaCCSprite:createWithSpriteFrameName("acQflx2018_quan.png",function()end)

			addShip(sp_bkg,ii)
		else
			sp_bkg = LuaCCSprite:createWithSpriteFrameName("acQflx2018_bkg2.png",function()end)
			sp_quan = LuaCCSprite:createWithSpriteFrameName("acQflx2018_quan.png",function()end)
			sp_quan:setScale(0.62)

			addReward(sp_bkg,ii)
		end
		sp_bkg:setAnchorPoint(ccp(0.5,0.5))
		sp_bkg:setPosition(posTb[ii][1],posTb[ii][2])
		tankBg:addChild(sp_bkg)

		sp_quan:setAnchorPoint(ccp(0.5,0.5))
		sp_quan:setPosition(sp_bkg:getContentSize().width*0.5,sp_bkg:getContentSize().height*0.5)
		sp_bkg:addChild(sp_quan,3)
		sp_quan:setOpacity(0)

		table.insert(self.eIconTb, sp_bkg)
		table.insert(self.eSpTb,sp_quan)
		table.insert(self.eAwTb, keyTb[ii] )
	end

	local titleLb2=GetTTFLabelWrap(getlocal(self.titleLbstr2,{10}),G_getLS(25,20),CCSizeMake(260,60),kCCTextAlignmentCenter,kCCVerticalTextAlignmentBottom)
	titleLb2:setAnchorPoint(ccp(0.5,0))
	titleLb2:setColor(ccc3(12,255,0))
	self.titleLb2=titleLb2
	titleLb2:setPosition(ccp(bkgW*0.5,30))
	tankBg:addChild(titleLb2)
end

function acQflx2018DialogTab1:showBattle(battleStr)
	local report=G_Json.decode(battleStr)
	local isAttacker=true
	local data={data={report=report},isAttacker=isAttacker,isReport=true}
	battleScene:initData(data)
end

function acQflx2018DialogTab1:initEnd()
	local rewardBg=LuaCCScale9Sprite:createWithSpriteFrameName("RegistrationAwardsBox.png",CCRect(40, 40, 1, 1),function()end)
	rewardBg:setContentSize(CCSizeMake(self.bgLayer:getContentSize().width-60,188))
	rewardBg:ignoreAnchorPointForPosition(false)
	rewardBg:setAnchorPoint(ccp(0.5,0))
	rewardBg:setIsSallow(false)
	rewardBg:setTouchPriority(-(self.layerNum-1)*20-2)
	self.bgLayer:addChild(rewardBg)
	rewardBg:setPosition(ccp(G_VisibleSizeWidth*0.5,30))
	rewardBg:setOpacity(0)

	local vo=acQflx2018VoApi:getAcVo()
	local oneGems=vo.cost				--一次抽奖需要金币
	local tenGems=vo.cost10

	local function btnCallback(tag,object)
  			if G_checkClickEnable()==false then
		        do
		            return
		        end
		    else
		        base.setWaitTime=G_getCurDeviceMillTime()
		    end 

		    PlayEffect(audioCfg.mouseClick)

		    local vo=acQflx2018VoApi:getAcVo()
			local free=0							--是否是第一次免费
			if acQflx2018VoApi:isToday()==true then
				free=1
			end

			local num
			if tag==1 then
				if free==1 and playerVoApi:getGems()<oneGems then
					GemsNotEnoughDialog(nil,nil,oneGems-playerVoApi:getGems(),self.layerNum+1,oneGems)
					do return end
				end
				num=1
			elseif tag==2 then
				if playerVoApi:getGems()<tenGems then
					GemsNotEnoughDialog(nil,nil,tenGems-playerVoApi:getGems(),self.layerNum+1,tenGems)
					do return end
				end
				num=10
			end
			
			local function lotteryCallback(fn,data)
		        local ret,sData=base:checkServerData(data)
		        if ret==true then
		        	if sData.data==nil then
		        		do return end
		        	end
		        	if sData.data.qflx2018 then
			        	acQflx2018VoApi:updateData(sData.data.qflx2018)
			        end
		        	
		        	local vo=acQflx2018VoApi:getAcVo()
		        	if tag==1 then
		        		if free==1 then
		            		playerVoApi:setValue("gems",playerVoApi:getGems()-oneGems)
		            	end
		            elseif tag==2 then
						playerVoApi:setValue("gems",playerVoApi:getGems()-tenGems)
					end

					--刷新活动数据
		        	local tipStr=""
		        	local getTank1=false
		        	local getTank2=false
		        	if sData.data.report then
						local awardData=sData.data.report

						local content = {}
						local msgContent = {}
						for k,v in pairs(awardData) do
							local award=FormatItem(v[1])[1]

							G_addPlayerAward(award.type,award.key,award.id,award.num,nil,true)
							local descStr = getlocal("active_lottery_reward_tank",{award.name,"*"..award.num})
							if v[2] and v[2]==1 then
								descStr = descStr..getlocal("activity_qunfenglaixi_tab1_chaojidajiang")
								table.insert(msgContent,{descStr,G_ColorYellowPro})
							else
								table.insert(msgContent,{descStr,G_ColorWhite})
							end
							table.insert(content,{award=award,point=v[2]})
						end
						
						self.bottomStr=""
		                if base.harmonyversion==1 and sData.data.qflx2018 and sData.data.qflx2018.hReward then
		                    local rd=FormatItem(sData.data.qflx2018.hReward[1])[1]
		                    G_addPlayerAward(rd.type,rd.key,rd.id,rd.num,nil,true)
		                    self.bottomStr=getlocal("sh_activity_equipSearch_buy_award",{rd.name,rd.num})
		                end
						if content and SizeOfTable(content)>1 then
                            local function confirmHandler(index)
                            	self:refresh()
                            end
                            smallDialog:showSearchEquipDialog("TankInforPanel.png",CCSizeMake(550,650),CCRect(0, 0, 400, 350),CCRect(130, 50, 1, 1),getlocal("activity_wheelFortune4_reward"),content,nil,true,self.layerNum+1,confirmHandler,true,true,nil,nil,true,msgContent,nil,nil,nil,nil,nil,nil,self.bottomStr)
                        else
                        	self:startEffect(content[1].award, content[1].point==1)
                        end
					end
					
					
		        end
			end
		    socketHelper:Qflx2018(1,num,lotteryCallback)
		-- end
		
	end

	local leftPosX=rewardBg:getContentSize().width/2-150
	local rightPosX=rewardBg:getContentSize().width/2+150

	local lbY=90
	local goldSp1=CCSprite:createWithSpriteFrameName("IconGold.png")
	goldSp1:setAnchorPoint(ccp(1,0.5))
    goldSp1:setPosition(ccp(leftPosX-10,lbY))
    rewardBg:addChild(goldSp1)
    goldSp1:setScale(1.5)
    self.goldSp1 = goldSp1

	local gemsLabel1=GetTTFLabel(oneGems,25)
	gemsLabel1:setAnchorPoint(ccp(0,0.5))
    gemsLabel1:setPosition(ccp(leftPosX,lbY))
    rewardBg:addChild(gemsLabel1,1)
    self.gemsLabel1 = gemsLabel1

	local goldSp2=CCSprite:createWithSpriteFrameName("IconGold.png")
	goldSp2:setAnchorPoint(ccp(1,0.5))
    goldSp2:setPosition(ccp(rightPosX-10,lbY))
    rewardBg:addChild(goldSp2)
    goldSp2:setScale(1.5)

	local gemsLabel2=GetTTFLabel(tenGems,25)
	gemsLabel2:setAnchorPoint(ccp(0,0.5))
    gemsLabel2:setPosition(ccp(rightPosX,lbY))
    rewardBg:addChild(gemsLabel2,1)
    
	local btnY=30
	local lotteryOneBtn=GetButtonItem("BtnCancleSmall.png","BtnCancleSmall_Down.png","BtnCancleSmall.png",btnCallback,1,self.btnLab1,25)
	lotteryOneBtn:setAnchorPoint(ccp(0.5,0.5))
    local lotteryMenu=CCMenu:createWithItem(lotteryOneBtn)
    lotteryMenu:setPosition(ccp(leftPosX,btnY))
    lotteryMenu:setTouchPriority(-(self.layerNum-1)*20-3)
    rewardBg:addChild(lotteryMenu,2)

	local lotteryTenBtn=GetButtonItem("BtnCancleSmall.png","BtnCancleSmall_Down.png","BtnCancleSmall.png",btnCallback,2,self.btnLab2,25)
	lotteryTenBtn:setAnchorPoint(ccp(0.5,0.5))
    local lotteryMenu1=CCMenu:createWithItem(lotteryTenBtn)
    lotteryMenu1:setPosition(ccp(rightPosX,btnY))
    lotteryMenu1:setTouchPriority(-(self.layerNum-1)*20-3)
    rewardBg:addChild(lotteryMenu1,2)
    self.lotteryTenBtn = lotteryTenBtn

    local vo=acQflx2018VoApi:getAcVo()
	local free=0							--是否是第一次免费
	if acQflx2018VoApi:isToday()==true then
		free=1
	end
    if free==0 then
		goldSp1:setVisible(false)
		lotteryTenBtn:setEnabled(false)
		gemsLabel1:setString(getlocal("daily_lotto_tip_2"))
		gemsLabel1:setPosition(leftPosX-25,lbY)
	else
		goldSp1:setVisible(true)
		lotteryTenBtn:setEnabled(true)
		gemsLabel1:setString(oneGems)
		gemsLabel1:setPosition(leftPosX,lbY)
	end
end

function acQflx2018DialogTab1:startEffect(award, isBig)
	self.award=award
	self.isBig=isBig
	self.state=1
	self.touchDialogBg:setPosition(getCenterPoint(self.bgLayer))
	local len=SizeOfTable(self.eSpTb)
	local idx=1
	local xhNum=1
	local addTime=0.6
	local function callFun()
		if xhNum>3 and award.key==self.eAwTb[idx] then
			local function callFun2()
				self:showAwardBefore(award,isBig, idx)
			end
			self.eSpTb[idx]:setOpacity(0)
			local fadeIn2=CCFadeIn:create(0.5)
			local fadeOut2=CCFadeOut:create(0.5)
			local subfunc2=CCCallFunc:create(callFun2)
			local acArr2=CCArray:create()
			acArr2:addObject(fadeIn2)
			acArr2:addObject(fadeOut2)
			acArr2:addObject(subfunc2)
			local seq2=CCSequence:create(acArr2)
            self.eSpTb[idx]:runAction(seq2)
            do return end
		else
			self.eSpTb[idx]:setOpacity(0)
			local fadeIn=CCFadeIn:create(addTime)
			local fadeOut=CCFadeOut:create(0.05)
			local subfunc=CCCallFunc:create(callFun)
			local acArr=CCArray:create()
			acArr:addObject(fadeIn)
			acArr:addObject(fadeOut)
			acArr:addObject(subfunc)
			local seq=CCSequence:create(acArr)
            self.eSpTb[idx]:runAction(seq)
		end
		idx=idx+1
		addTime=addTime-0.1
		if addTime<0.1 then
			addTime = 0.1
		end
		if idx>len then
			idx=1
			xhNum=xhNum+1
		end
	end
	callFun()
end

function acQflx2018DialogTab1:effectEnd()
	if self.eSp then
		self.eSp:stopAllActions()
		self.eSp:removeFromParentAndCleanup(true)
		self.eSp=nil
	end

	for k,v in pairs(self.eSpTb) do
		v:stopAllActions()
		v:setOpacity(0)
	end

	self.bgLayer:stopAllActions()
	self.state=2
	self.touchDialogBg:setPosition(ccp(10000,0))
	self:refresh()
end

function acQflx2018DialogTab1:showAwardBefore(award,isBig, idx)
	local targetSp = self.eIconTb[idx]
	local px=targetSp:getPositionX()
	local py=targetSp:getPositionY()
	local eSp=CCSprite:createWithSpriteFrameName("acfnlx_effect_1.png")
	eSp:setAnchorPoint(ccp(0.5,0.5))
	eSp:setScale(isBig and 2 or 1.2)
	eSp:setPosition(ccp(px,py))
	local pzArr1=CCArray:create()
    for kk=1,10 do
        local nameStr="acfnlx_effect_"..kk..".png"
        local frame = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName(nameStr)
        pzArr1:addObject(frame)
    end
    local animation=CCAnimation:createWithSpriteFrames(pzArr1)
    animation:setDelayPerUnit(0.1)
    local animate=CCAnimate:create(animation)
    local repeatForever=CCRepeatForever:create(animate)
    eSp:runAction(repeatForever)
    self.eSp=eSp
    self.tankBg:addChild(eSp,10)

    local function callFun()
		self:showAward(award, isBig)
	end

	local acArr = CCArray:create()
    local callBackFun1 = CCCallFunc:create(callFun)
    local delayTime1 = CCDelayTime:create(2)
    acArr:addObject(delayTime1)
    acArr:addObject(callBackFun1)
    local seq = CCSequence:create(acArr)
    self.bgLayer:runAction(seq)
end

function acQflx2018DialogTab1:refresh()
	local vo=acQflx2018VoApi:getAcVo()
	local free=0							--是否是第一次免费
	if acQflx2018VoApi:isToday()==true then
		free=1
	end
	
	local leftPosX=(G_VisibleSizeWidth-60)*0.5-150
	local lbY=90

	local oneGems=vo.cost
	if free==0 then
		self.goldSp1:setVisible(false)
		self.lotteryTenBtn:setEnabled(false)
		self.gemsLabel1:setString(getlocal("daily_lotto_tip_2"))
		self.gemsLabel1:setPosition(leftPosX-25,lbY)
	else
		self.goldSp1:setVisible(true)
		self.lotteryTenBtn:setEnabled(true)
		self.gemsLabel1:setString(oneGems)
		self.gemsLabel1:setPosition(leftPosX,lbY)
	end

	local lastNum=acQflx2018VoApi:lastNum()
	local showNum=acQflx2018VoApi:awardNum()
	self.shipLbTb[1]:setString("*"..showNum)
	self.shipLbTb[2]:setString("*"..showNum)
	self.shipLbTb[3]:setString("*"..showNum)

	if showNum>=vo.limintNum then
		self.titleLb2:setString(getlocal("activity_qunfenglaixi_tab1_midStr2"))
	else
		self.titleLb2:setString(getlocal(self.titleLbstr2,{lastNum}))
	end
end

function acQflx2018DialogTab1:tick( ... )
	local today=acQflx2018VoApi:isToday()
	if self.isToday~=today then
		self:refresh()
		self.isToday=today
	end
end

function acQflx2018DialogTab1:showAward(item)
	local function callFun( ... )
		self:effectEnd()
    end
    require "luascript/script/game/scene/gamedialog/activityAndNote/acMingjiangpeiyangSmallDialog"
    local newTitleSpStr = "openYear_award_title_bkg.png"
    acMingjiangpeiyangSmallDialog:showGetRewardItemsDialog("TankInforPanel.png",CCSizeMake(550,500),CCRect(130, 50, 1, 1),getlocal("BossBattle_lookReward"),self.bottomStr,nil,{{award=item}},false,self.layerNum+1,nil,getlocal("confirm"),callFun,nil,nil,nil,true,false,newTitleSpStr)
end

function acQflx2018DialogTab1:initShenHe()
	self.bottomStr=""
	local vo=acQflx2018VoApi:getAcVo()
	local tankIdStr = acQflx2018VoApi:getAllTankId()[1]
	local tankId=(tonumber(tankIdStr) or tonumber(RemoveFirstChar(tankIdStr)))
	local tankNameStr=getlocal(tankCfg[tankId].name)
    local addNum=vo.drawNum   
	local version=vo.cfg
    if base.harmonyversion==1 then
        local rewardData = G_getShenHeAward(acQflx2018VoApi.name)
        local reward = FormatItem(rewardData)[1]
        
        self.btnLab1=getlocal("sh_activity_gsgc_multi",{1})
        self.btnLab2=getlocal("sh_activity_gsgc_multi",{10})

        self.tabStr = {"\n",getlocal("sh_ac_qflx2018_tab1_info4"),"\n",getlocal("sh_ac_qflx2018_tab1_info3",{addNum}),"\n",getlocal("sh_ac_qflx2018_tab1_info2",{reward.name}),"\n",getlocal("sh_ac_qflx2018_tab1_info1",{reward.name}),"\n"}
        
        local shenHedescLb=GetTTFLabel(getlocal("sh_ac_qflx2018_tab1_desc",{reward.name}),25)
	    shenHedescLb:setAnchorPoint(ccp(0.5,0))
	    shenHedescLb:setPosition(ccp(G_VisibleSizeWidth*0.5,135))
	    shenHedescLb:setColor(G_ColorYellowPro)
	    self.bgLayer:addChild(shenHedescLb)

		self.titleLbstr2="sh_activity_qunfenglaixi_tab1_midStr"
		self.descStr=getlocal("sh_ac_qflx2018_tab1_desc_"..version,{reward.name})
    else
        self.btnLab1=getlocal("active_lottery_btn1")
        self.btnLab2=getlocal("active_lottery_btn2")
        
        self.tabStr = {"\n",getlocal("ac_qflx2018_tab1_info3",{tankNameStr}),"\n",getlocal("ac_qflx2018_tab1_info2",{addNum}),"\n",getlocal("ac_qflx2018_tab1_info1","\n")}
        
		self.titleLbstr2="activity_qunfenglaixi_tab1_midStr"
		self.descStr=getlocal("ac_qflx2018_tab1_desc_"..version)
    end
end

