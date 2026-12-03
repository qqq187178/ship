acQunfenglaixiDialogTab1={}

function acQunfenglaixiDialogTab1:new()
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
	self.state=2
	return nc
end

function acQunfenglaixiDialogTab1:init(layerNum)
	self.bgLayer=CCLayer:create()
	self.layerNum=layerNum
	
	self:initShenHe()
	self:initTitle()
	self:initMid2()
	self:initEnd()
	self:refresh()
	return self.bgLayer
end

function acQunfenglaixiDialogTab1:initTitle()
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

	local vo=acQunfenglaixiVoApi:getAcVo()
	local titleW = G_VisibleSizeWidth - 20
  
	CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
	CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
	local backSprie =CCSprite:create("public/activity_common_title_bkg.jpg")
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

  local tankIdStr = acQunfenglaixiVoApi:getTankId()
	local tankId=(tonumber(tankIdStr) or tonumber(RemoveFirstChar(tankIdStr)))
	local iconUrl = tankCfg[tankId].iconBig
  local girlSp =CCSprite:createWithSpriteFrameName(iconUrl)
  girlSp:setAnchorPoint(ccp(0,1))
  girlSp:setScale(0.4)
  girlSp:setPosition(ccp(0, G_VisibleSizeHeight - 190))
  self.bgLayer:addChild(girlSp)

  local titileH = backSprie:getContentSize().height
  local function touch(tag,object)
    PlayEffect(audioCfg.mouseClick)
    local tabColor ={};
    local td=smallDialog:new()
    local tankNameStr=getlocal(tankCfg[tankId].name)
    local addNum=vo.drawNum    
    local sd=smallDialog:new()
	local dialogLayer=sd:init("PanelPopup.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),nil,true,true,self.layerNum+1,self.tabStr,25,nil,nil,nil,true)
	sceneGame:addChild(dialogLayer,self.layerNum+1)
  end
  local menuItemDesc=GetButtonItem("BtnInfor.png","BtnInfor_Down.png","BtnInfor_Down.png",touch,nil,nil,0)
  menuItemDesc:setAnchorPoint(ccp(0.5,0.5))
  menuItemDesc:setScale(0.8)
  local menuDesc=CCMenu:createWithItem(menuItemDesc)
  menuDesc:setTouchPriority(-(self.layerNum-1)*20-5)
  menuDesc:setPosition(ccp(titleW - 60, titileH-30))
  backSprie:addChild(menuDesc,1)
  
  
  local timeTime = GetTTFLabel(getlocal("activity_timeLabel"),24)
  timeTime:setAnchorPoint(ccp(0.5,1))
  timeTime:setColor(G_ColorYellowPro)
  timeTime:setPosition(ccp(titleW * 0.6, titileH -5))
  backSprie:addChild(timeTime,3)
  local vo = acQunfenglaixiVoApi:getAcVo()
  if vo then
      local timeStr=activityVoApi:getActivityTimeStr(vo.st,vo.acEt)
      local timeLb=GetTTFLabel(timeStr,24)
      timeLb:setAnchorPoint(ccp(0.5,1))
      timeLb:setPosition(titleW * 0.6, titileH - 30)
      backSprie:addChild(timeLb,3)
      timeLb:setColor(G_ColorYellow)
  end

  local desLabel = G_LabelTableView(CCSizeMake(G_VisibleSizeWidth-250,90),self.descStrV,24,kCCTextAlignmentLeft)
  desLabel:setTableViewTouchPriority(-(self.layerNum-1)*20-5)
  desLabel:setMaxDisToBottomOrTop(70)
  desLabel:setAnchorPoint(ccp(0,0.5))
  desLabel:setPosition(ccp(200, titileH/2-70))
  backSprie:addChild(desLabel,5)
end

function acQunfenglaixiDialogTab1:initMid2()
	local addH = 10
	if G_isIphone5()==true or G_isIphoneX() == true then
        addH = -90
    end

	local tankBg = LuaCCSprite:createWithSpriteFrameName("acfnlx_bkg1.png",function()end)
	tankBg:setAnchorPoint(ccp(0.5,1))
	tankBg:setPosition(ccp(G_VisibleSizeWidth*0.5,G_VisibleSizeHeight-350+addH))
	self.bgLayer:addChild(tankBg)
	self.tankBg=tankBg

	local bkgW = tankBg:getContentSize().width
	local bkgH = tankBg:getContentSize().height

	local titleBg1 = LuaCCSprite:createWithSpriteFrameName("acfnlx_bkg_title.png",function()end)
	titleBg1:setAnchorPoint(ccp(0.5,1))
	titleBg1:setPosition(ccp(bkgW*0.5,bkgH-20))
	tankBg:addChild(titleBg1)

	local titleLb1 = GetTTFLabel(getlocal("activity_qunfenglaixi_tab1_title1"),25)
	titleLb1:setAnchorPoint(ccp(0.5,1))
	titleLb1:setColor(ccc3(12,255,0))
	titleLb1:setPosition(ccp(bkgW*0.5,titleBg1:getPositionY()-5))
	tankBg:addChild(titleLb1)

	local titleBg2 = LuaCCSprite:createWithSpriteFrameName("acfnlx_bkg_title.png",function()end)
	titleBg2:setAnchorPoint(ccp(0.5,1))
	titleBg2:setPosition(ccp(bkgW*0.5,bkgH-160))
	tankBg:addChild(titleBg2)

	local titleLb2 = GetTTFLabel(getlocal("activity_qunfenglaixi_tab1_title2"),25)
	titleLb2:setAnchorPoint(ccp(0.5,1))
	titleLb2:setColor(ccc3(12,255,0))
	titleLb2:setPosition(ccp(bkgW*0.5,titleBg2:getPositionY()-5))
	tankBg:addChild(titleLb2)

	local tankSp1 = LuaCCSprite:createWithSpriteFrameName("acfnlx_bkg_ship.png",function()end)
	tankSp1:setAnchorPoint(ccp(0.5,0))
	tankSp1:setPosition(bkgW*0.25,70)
	tankBg:addChild(tankSp1)

	local tankSp2 = LuaCCSprite:createWithSpriteFrameName("acfnlx_bkg_ship.png",function()end)
	tankSp2:setAnchorPoint(ccp(0.5,0))
	tankSp2:setPosition(bkgW*0.75,tankSp1:getPositionY())
	tankBg:addChild(tankSp2)

	local tankAllIdStr,tankAllReport = acQunfenglaixiVoApi:getAllTankId()
	local tankId1=(tonumber(tankAllIdStr[1]) or tonumber(RemoveFirstChar(tankAllIdStr[1])))
	local tankId2=(tonumber(tankAllIdStr[2]) or tonumber(RemoveFirstChar(tankAllIdStr[2])))

	local tankSp11 = LuaCCSprite:createWithSpriteFrameName("acfnlx_bkg_ship2.png",function()end)
	tankSp11:setAnchorPoint(ccp(0.5,0))
	tankSp11:setScale(2)
	tankSp11:setPosition(bkgW*0.25,tankSp1:getPositionY())
	tankBg:addChild(tankSp11)
	tankSp11:setOpacity(0)

	local tankSp22 = LuaCCSprite:createWithSpriteFrameName("acfnlx_bkg_ship2.png",function()end)
	tankSp22:setAnchorPoint(ccp(0.5,0))
	tankSp22:setScale(2)
	tankSp22:setPosition(bkgW*0.75,tankSp1:getPositionY())
	tankBg:addChild(tankSp22)
	tankSp22:setOpacity(0)

	local bigRewardsCfg=acQunfenglaixiVoApi:getBigRewardsCfg()
	local rewardNumTb=acQunfenglaixiVoApi:getAwardNum()
    local award = FormatItem(bigRewardsCfg,nil, true)
	for i=1,6 do
		local iconBg = LuaCCSprite:createWithSpriteFrameName("acfnlx_bkg_icon.png",function()end)
		iconBg:setAnchorPoint(ccp(0,0))
		iconBg:setPosition(40+(i-1)*92,titleBg2:getPositionY())
		tankBg:addChild(iconBg)

		local iconBg2 = LuaCCSprite:createWithSpriteFrameName("acfnlx_bkg_icon2.png",function()end)
		iconBg2:setAnchorPoint(ccp(0,0))
		iconBg2:setPosition(iconBg:getPositionX()+6,iconBg:getPositionY()+4)
		tankBg:addChild(iconBg2,2)

		if award[i] then
			local function checkTvScroll()
		        propInfoDialog:create(sceneGame,award[i],self.layerNum+1,nil,nil,nil,nil,nil,nil,true)
		        return false
		    end

			local icon,iconScale = G_getItemIcon(award[i],80,true,self.layerNum+1,checkTvScroll)
			icon:setTouchPriority(-(self.layerNum-1)*20-3)
			tankBg:addChild(icon)
			icon:setAnchorPoint(ccp(0,0))
			icon:setPosition(iconBg2:getPositionX()+4,iconBg2:getPositionY()+6)

			local numTb=rewardNumTb[i]
			local maxNum=numTb[2] or 1
			local numStr=""
			if maxNum==1 then
				numStr = "x"..numTb[1]
			else
				numStr="x"..numTb[1].."-"..maxNum
			end
			local numLabel=GetTTFLabel(numStr,25)
			numLabel:setAnchorPoint(ccp(1,0))
			numLabel:setScale(1/iconScale)
			numLabel:setPosition(icon:getContentSize().width-5, 5)
			icon:addChild(numLabel,1)
		end
		iconBg2:setOpacity(0)
		table.insert(self.eIconTb, iconBg)
		table.insert(self.eSpTb,iconBg2)
		table.insert(self.eAwTb, award[i].key)
	end

	table.insert(self.eSpTb,tankSp11)
	table.insert(self.eAwTb, "a"..tankId1)
	table.insert(self.eSpTb,tankSp22)
	table.insert(self.eAwTb, "a"..tankId2)

	local function touchaTank1()
		if G_checkClickEnable()==false then
            do
                return
            end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)
        require "luascript/script/componet/tankInfoDialog"
        tankInfoDialog:create(nil,tankId1,self.layerNum+1)
	end

	local iconUrl = tankCfg[tankId1].iconBig
	local girlSp = LuaCCSprite:createWithSpriteFrameName(iconUrl,touchaTank1)
	girlSp:setTouchPriority(-(self.layerNum-1)*20-4)
	girlSp:setAnchorPoint(ccp(0.5,0.5))
	girlSp:setScale(0.6)
	girlSp:setPosition(ccp(tankSp1:getPositionX(),tankSp1:getPositionY()+tankSp1:getContentSize().height*0.7))
	tankBg:addChild(girlSp,3)

	--播放动画按钮 first
	local function touchAction1(tag,object )
		self:showBattle(tankAllReport[1])
	end 
	local playBtn1 = GetButtonItem("acfnlx_bkg_btn_up.png","acfnlx_bkg_btn_down.png","acfnlx_bkg_btn_down.png",touchAction1,nil,nil,0)
	playBtn1:setAnchorPoint(ccp(0,0))
	local playMenu1 = CCMenu:createWithItem(playBtn1)
	playMenu1:setTouchPriority(-(self.layerNum-1)*20-4)
	playMenu1:setPosition(ccp(50,80))
	tankBg:addChild(playMenu1)

	local tankLb1=GetBMLabel("*10",G_FontAlliance,20)
	tankLb1:setScale(0.5)
    tankBg:addChild(tankLb1,2)
    tankLb1:setAnchorPoint(ccp(0.5,0))
    self.tankLb1 = tankLb1
    tankLb1:setPosition(ccp(tankSp1:getPositionX(),tankSp1:getPositionY()+50))


	local function touchaTank2()
		if G_checkClickEnable()==false then
            do
                return
            end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)
        require "luascript/script/componet/tankInfoDialog"
        tankInfoDialog:create(nil,tankId2,self.layerNum+1)
	end

	local iconUrl = tankCfg[tankId2].iconBig
	local girlSp = LuaCCSprite:createWithSpriteFrameName(iconUrl,touchaTank2)
	girlSp:setTouchPriority(-(self.layerNum-1)*20-4)
	girlSp:setAnchorPoint(ccp(0.5,0.5))
	girlSp:setScale(0.6)
	girlSp:setPosition(ccp(tankSp2:getPositionX(),tankSp2:getPositionY()+tankSp2:getContentSize().height*0.7))
	tankBg:addChild(girlSp,3)

	--播放动画按钮 first
	local function touchAction2(tag,object )
		self:showBattle(tankAllReport[2])
	end 
	local playBtn2 = GetButtonItem("acfnlx_bkg_btn_up.png","acfnlx_bkg_btn_down.png","acfnlx_bkg_btn_down.png",touchAction2,nil,nil,0)
	playBtn2:setAnchorPoint(ccp(0,0))
	local playMenu2 = CCMenu:createWithItem(playBtn2)
	playMenu2:setTouchPriority(-(self.layerNum-1)*20-4)
	playMenu2:setPosition(ccp(bkgW-100,80))
	tankBg:addChild(playMenu2)

	local tankLb2=GetBMLabel("*10",G_FontAlliance,20)
	tankLb2:setScale(0.5)
    tankBg:addChild(tankLb2,2)
    tankLb2:setAnchorPoint(ccp(0.5,0))
    self.tankLb2=tankLb2
    tankLb2:setPosition(ccp(tankSp2:getPositionX(),tankSp2:getPositionY()+50))

    local fontSize = 25
    if G_getCurChoseLanguage()~="cn" and G_getCurChoseLanguage()~="tw"  then
        fontSize = 20
    end
	local titleLb2=GetTTFLabelWrap(getlocal(self.titleLbstr2,{10}),fontSize,CCSizeMake(260,60),kCCTextAlignmentCenter,kCCVerticalTextAlignmentBottom)
	titleLb2:setAnchorPoint(ccp(0.5,0))
	titleLb2:setColor(ccc3(12,255,0))
	self.titleLb2=titleLb2
	titleLb2:setPosition(ccp(bkgW*0.5,80))
	tankBg:addChild(titleLb2)
end

function acQunfenglaixiDialogTab1:addFight()

end

function acQunfenglaixiDialogTab1:showBattle(battleStr)
	local report=G_Json.decode(battleStr)
	local isAttacker=true
	local data={data={report=report},isAttacker=isAttacker,isReport=true}
	battleScene:initData(data)
end

function acQunfenglaixiDialogTab1:initEnd()
	local function cellClick( ... )
				-- body
	end 

	local rewardBg=LuaCCScale9Sprite:createWithSpriteFrameName("RegistrationAwardsBox.png",CCRect(40, 40, 1, 1),cellClick)
	rewardBg:setContentSize(CCSizeMake(self.bgLayer:getContentSize().width-60,188))
	rewardBg:ignoreAnchorPointForPosition(false)
	rewardBg:setAnchorPoint(ccp(0.5,0))
	rewardBg:setIsSallow(false)
	rewardBg:setTouchPriority(-(self.layerNum-1)*20-2)
	self.bgLayer:addChild(rewardBg)
	rewardBg:setPosition(ccp(G_VisibleSizeWidth*0.5,30))
	rewardBg:setOpacity(0)

	local gemCost=acQunfenglaixiVoApi:getLotteryOnceCost()--cfg.serverreward.gemCost
	local oneGems=gemCost				--一次抽奖需要金币
	local tenGems=acQunfenglaixiVoApi:getLotteryTenCost()			--十次抽奖需要金币

	local function btnCallback(tag,object)
		-- if self and self.tv1 and self.tv1:getScrollEnable()==true and self.tv1:getIsScrolled()==false then
  			if G_checkClickEnable()==false then
		        do
		            return
		        end
		    else
		        base.setWaitTime=G_getCurDeviceMillTime()
		    end 

		    PlayEffect(audioCfg.mouseClick)

		    local vo=acQunfenglaixiVoApi:getAcVo()
			local free=0							--是否是第一次免费
			if acQunfenglaixiVoApi:isToday()==true then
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
		        	if sData.data.qunfenglaixi then
			        	acQunfenglaixiVoApi:updateData(sData.data.qunfenglaixi)
			        end
		        	
		        	local vo=acQunfenglaixiVoApi:getAcVo()
					-- local free=0							--是否是第一次免费
					-- if acQunfenglaixiVoApi:isToday()==true then
					-- 	free=1
					-- end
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
						local tankIdStr = acQunfenglaixiVoApi:getTankId()
						local tankId=(tonumber(tankIdStr) or tonumber(RemoveFirstChar(tankIdStr)))

                        -- local isHasT99=false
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

                            -- if v.t==tankIdStr and v.p=="o" and v.n>9 then
                            --     isHasT99=true
                            -- end
						end

                        -- if isHasT99==true then
                        --     --聊天公告
                        --     local nameData={key=tankCfg[tankId].name,param={}}
                        --     local acName = getlocal("activity_qunfenglaixi_title")
                        --     local message={key="chatSystemMessage18",param={playerVoApi:getPlayerName(),acName,nameData}}
                        --     chatVoApi:sendSystemMessage(message)
                        -- end
						
						self.bottomStr=""
		                if base.harmonyversion==1 and sData.data.qunfenglaixi and sData.data.qunfenglaixi.hReward then
		                    local rd=FormatItem(sData.data.qunfenglaixi.hReward[1])[1]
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
		    socketHelper:qunfenglaixi(1,num,lotteryCallback)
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
    
    local BtnStrSize = 25
    if G_getCurChoseLanguage() =="de" or G_getCurChoseLanguage() =="ru" then
        BtnStrSize = 20
    elseif G_getCurChoseLanguage() =="fr" then
        BtnStrSize = 20
    end

	local btnY=30
	local lotteryOneBtn=GetButtonItem("BtnRecharge.png","BtnRecharge_Down.png","BtnRecharge_Down.png",btnCallback,1,self.btnLab1,BtnStrSize)
	lotteryOneBtn:setAnchorPoint(ccp(0.5,0.5))
    local lotteryMenu=CCMenu:createWithItem(lotteryOneBtn)
    lotteryMenu:setPosition(ccp(leftPosX,btnY))
    lotteryMenu:setTouchPriority(-(self.layerNum-1)*20-3)
    rewardBg:addChild(lotteryMenu,2)

	local lotteryTenBtn=GetButtonItem("BtnRecharge.png","BtnRecharge_Down.png","BtnRecharge_Down.png",btnCallback,2,self.btnLab2,BtnStrSize)
	lotteryTenBtn:setAnchorPoint(ccp(0.5,0.5))
    local lotteryMenu1=CCMenu:createWithItem(lotteryTenBtn)
    lotteryMenu1:setPosition(ccp(rightPosX,btnY))
    lotteryMenu1:setTouchPriority(-(self.layerNum-1)*20-3)
    rewardBg:addChild(lotteryMenu1,2)
    self.lotteryTenBtn = lotteryTenBtn

    local vo=acQunfenglaixiVoApi:getAcVo()
	local free=0							--是否是第一次免费
	if acQunfenglaixiVoApi:isToday()==true then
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

function acQunfenglaixiDialogTab1:startEffect(award, isBig)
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
			if isBig then
				if award.key==self.eAwTb[7] then
					idx=7
				else
					idx=8
				end
			end
			local function callFun2()
				self:showAwardBefore(award, isBig, idx)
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

function acQunfenglaixiDialogTab1:effectEnd()
	if self.p1 then
		self.p1:removeFromParentAndCleanup(true)
		self.p1=nil
	end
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
end

function acQunfenglaixiDialogTab1:showAwardBefore(award, isBig, idx)
	if isBig then
		if award.key==self.eAwTb[7] then
			idx=7
		else
			idx=8
		end

		local targetSp = self.eSpTb[idx]
		local px=targetSp:getPositionX()
		local py=targetSp:getPositionY()+targetSp:getContentSize().height
		local p1 = CCParticleSystemQuad:create("public/honetaircraftcarrierlight.plist")
		p1:setPositionType(kCCPositionTypeGrouped)
		p1:setScale(0.8)
		p1:setAnchorPoint(ccp(0.5,0.5))
		p1:setPosition(ccp(px,py+20))
	    -- p1:setAutoRemoveOnFinish(true) -- 自动移除
	    self.p1 = p1
		self.tankBg:addChild(p1,10)

		local function callFun()
			self:showAward(award, isBig)
		end

		local acArr = CCArray:create()
	    local callBackFun1 = CCCallFunc:create(callFun)
	    local delayTime1 = CCDelayTime:create(3)
	    acArr:addObject(delayTime1)
	    acArr:addObject(callBackFun1)
	    local seq = CCSequence:create(acArr)
	    self.bgLayer:runAction(seq)
	else
		local targetSp = self.eSpTb[idx]
		local px=targetSp:getPositionX()+targetSp:getContentSize().width*0.5
		local py=targetSp:getPositionY()+targetSp:getContentSize().height*0.5
		local eSp=CCSprite:createWithSpriteFrameName("acfnlx_effect_1.png")
		eSp:setAnchorPoint(ccp(0.5,0.5))
		eSp:setScale(1.1)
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
end

function acQunfenglaixiDialogTab1:refresh()
	local vo=acQunfenglaixiVoApi:getAcVo()
	local free=0							--是否是第一次免费
	if acQunfenglaixiVoApi:isToday()==true then
		free=1
	end
	local leftPosX=(G_VisibleSizeWidth-60)*0.5-150
	local lbY=90

	local oneGems=acQunfenglaixiVoApi:getLotteryOnceCost()				--一次抽奖需要金币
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

	local lastNum=acQunfenglaixiVoApi:lastNum()
	local awardNum=acQunfenglaixiVoApi:awardNum()
	self.tankLb1:setString("*"..awardNum)
	self.tankLb2:setString("*"..awardNum)

	if awardNum>= vo.limintNum then
		self.titleLb2:setString(getlocal("activity_qunfenglaixi_tab1_midStr2"))
	else
		self.titleLb2:setString(getlocal(self.titleLbstr2,{lastNum}))
	end
end

function acQunfenglaixiDialogTab1:tick( ... )
	local today=acQunfenglaixiVoApi:isToday()
	if self.isToday~=today then
		self:refresh()
		self.isToday=today
	end
end

function acQunfenglaixiDialogTab1:showAward(item,isUnlock)
	local function callFun( ... )
		self:effectEnd()
    	self:refresh()
    end
    require "luascript/script/game/scene/gamedialog/activityAndNote/acMingjiangpeiyangSmallDialog"
    local newTitleSpStr = "openYear_award_title_bkg.png"
    acMingjiangpeiyangSmallDialog:showGetRewardItemsDialog("TankInforPanel.png",CCSizeMake(550,500),CCRect(130, 50, 1, 1),getlocal("BossBattle_lookReward"),self.bottomStr,nil,{{award=item}},false,self.layerNum+1,nil,getlocal("confirm"),callFun,nil,nil,nil,true,false,newTitleSpStr)
end

function acQunfenglaixiDialogTab1:disposeRewardLayer()
    CCTextureCache:sharedTextureCache():removeTextureForKey("public/superEquip/superEquipGetBigBg.jpg")
    self:clearChildLayer()
    
    if self.rewardLayer then
        self.rewardLayer:removeAllChildrenWithCleanup(true)                   
        self.rewardLayer:removeFromParentAndCleanup(true)
        self.rewardLayer = nil
    end
end

function acQunfenglaixiDialogTab1:initShenHe()
	self.bottomStr=""
	local vo=acQunfenglaixiVoApi:getAcVo()
	local tankIdStr = acQunfenglaixiVoApi:getTankId()
	local tankId=(tonumber(tankIdStr) or tonumber(RemoveFirstChar(tankIdStr)))
	local tankNameStr=getlocal(tankCfg[tankId].name)
    local addNum=vo.drawNum   
    if base.harmonyversion==1 then
        local rewardData = G_getShenHeAward(acQunfenglaixiVoApi.name)
        local reward = FormatItem(rewardData)[1]
        
        self.btnLab1=getlocal("sh_feixutansuo_btn_lb0",{reward.name,1})
        self.btnLab2=getlocal("sh_feixutansuo_btn_lb0",{reward.name,10})

        self.tabStr = {"\n",getlocal("sh_activity_qunfenglaixi_Tab1_desc4"),"\n",getlocal("sh_activity_qunfenglaixi_Tab1_desc3",{addNum}),"\n",getlocal("sh_activity_qunfenglaixi_Tab1_desc2",{reward.name}),"\n",getlocal("sh_activity_qunfenglaixi_Tab1_desc1",{reward.name}),"\n"}
        
        local shenHedescLb=GetTTFLabel(getlocal("sh_active_qunfenglaixi_shenHeDesc",{reward.name}),25)
	    shenHedescLb:setAnchorPoint(ccp(0.5,0))
	    shenHedescLb:setPosition(ccp(G_VisibleSizeWidth*0.5,135))
	    shenHedescLb:setColor(G_ColorYellowPro)
	    self.bgLayer:addChild(shenHedescLb)

	    self.descStrV=""
	    local version=acQunfenglaixiVoApi:getVersion()
		self.descStrV = getlocal("sh_activity_qunfenglaixi_tab1_desc",{reward.name})
		if version>1 then
			self.descStrV = getlocal("sh_activity_qunfenglaixi_tab1_desc_"..version,{reward.name})
		end
		self.titleLbstr2="sh_activity_qunfenglaixi_tab1_midStr"
    else
        self.btnLab1=getlocal("active_lottery_btn1")
        self.btnLab2=getlocal("active_lottery_btn2")
        
        self.tabStr = {"\n",getlocal("activity_qunfenglaixi_Tab1_desc3",{tankNameStr}),"\n",getlocal("activity_qunfenglaixi_Tab1_desc2",{addNum}),"\n",getlocal("activity_qunfenglaixi_Tab1_desc1","\n")}
        
        self.descStrV=""
	    local version=acQunfenglaixiVoApi:getVersion()
		self.descStrV = getlocal("activity_qunfenglaixi_tab1_desc")
		if version>1 then
			self.descStrV = getlocal("activity_qunfenglaixi_tab1_desc_"..version)
		end
		self.titleLbstr2="activity_qunfenglaixi_tab1_midStr"
    end
end

