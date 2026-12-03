vipDetailDialog = {}

function vipDetailDialog:new()
	local nc={}
	setmetatable(nc,self)
	self.__index=self
	nc.id=1
	self.bgLayer=nil
	nc.tvH = 190
	self.startHeight=345--375
	self.vipTitleHeight = nil
	self.lastSelected = nil --上一次选择显示的vip
	self.selectedBgTb = nil
    self.isMaxVip = false
    self.showDrawFlag = nil -- 要不要展示抽奖
	self.heightTab={}--存储vip展示信息(num 存储展示信息的总高度，data 存储展示的信息文字)
	return nc
end

function vipDetailDialog:init(layerNum,id)
    self.BoxCanRefresh = true
      
    self.bgLayer=CCLayer:create()
    self.layerNum=layerNum
    self.id=id
    self.selectedBgTb = {}
    self.lastSelected = id-1
    if G_isIphone5() == true or G_isIphoneX() == true then
        self.vipTitleHeight = 55
    else
        self.vipTitleHeight = 65
    end

    local maxVip=playerVoApi:getMaxLvByKey("maxVip")
    if maxVip == self.lastSelected then
        self.isMaxVip = true
        self.showDrawFlag = 0 -- 0 展示抽奖 1 展示超值礼包
        self.changeInterval = 10 -- 轮换的时间间隔
        self.changeTS = nil
    end
  
    self.cellNum=playerVoApi:getMaxLvByKey("maxVip")+1
    self:initTableView()

    self:showVipDetail(false,self.lastSelected)
  
    return self.bgLayer
  end

  function vipDetailDialog:initTableView()
  
	local titleBg = CCSprite:createWithSpriteFrameName("vipDaily_titleBg.png")
    titleBg:setAnchorPoint(ccp(0,1))
    titleBg:setPosition(ccp(0,G_VisibleSizeHeight-self.startHeight))
    self.bgLayer:addChild(titleBg)

    self.startHeight = self.startHeight + titleBg:getContentSize().height

    local titleLb = GetTTFLabel(getlocal("player_photo_titleByVip"),24)
    titleLb:setAnchorPoint(ccp(0, 0))
    -- titleLb:setColor(G_ColorYellow)
    titleLb:setPosition(ccp(30,5))
    titleLb:setColor(G_ColorYellow)
    titleBg:addChild(titleLb)

    local str = getlocal("VIP0")

    if self.lastSelected ~=0 then
	    local nowVipIcon = CCSprite:createWithSpriteFrameName("chatVip"..self.lastSelected..".png")
	    nowVipIcon:setAnchorPoint(ccp(0,0))
	    nowVipIcon:setPosition(ccp(titleBg:getContentSize().width-210,7))
	    titleBg:addChild(nowVipIcon)
	else
		local vip0Lb1 = GetTTFLabel(str,20)
		vip0Lb1:setAnchorPoint(ccp(0,0))
	    vip0Lb1:setPosition(ccp(titleBg:getContentSize().width-205,7))
	    titleBg:addChild(vip0Lb1)
	    vip0Lb1:setColor(G_ColorYellow)
	end
	-- playerVoApi:getMaxLvByKey("maxVip")

    if self.lastSelected-1>0 then
    	local nextVipIcon = CCSprite:createWithSpriteFrameName("chatVip"..(self.lastSelected-1)..".png")
    	nextVipIcon:setAnchorPoint(ccp(0,0))
    	nextVipIcon:setPosition(ccp(titleBg:getContentSize().width-85,7))
    	titleBg:addChild(nextVipIcon)
    elseif self.lastSelected-1== 0 then
    	local vip0Lb2 = GetTTFLabel(str,20)
		vip0Lb2:setAnchorPoint(ccp(0,0))
	    vip0Lb2:setPosition(ccp(titleBg:getContentSize().width-85,7))
	    titleBg:addChild(vip0Lb2)
	    vip0Lb2:setColor(G_ColorYellow)
    end

    self:initBox()
    self:showTurnContent()
end

-- 定时轮换
function vipDetailDialog:showTurnContent()
    if self.isMaxVip == true then
        local buyFlag = vipVoApi:getlibaoFlag(self.lastSelected+1)
        if buyFlag == false then
            local function changeShowFunc()
                if (self.changeTS == nil or (self.changeTS and base.serverTime >= self.changeTS + self.changeInterval)) then
                    self.changeTS = base.serverTime
                    local temp = self.showDrawFlag
                    self.showDrawFlag = temp == 0 and 1 or 0
                    local cfg = vipVoApi:getVipCfgByVip(self.lastSelected)
                    if cfg and SizeOfTable(cfg) > 0 then
                        G_addOneEff(self.bgLayer, ccp(G_VisibleSizeWidth - 149 - 25, 80 + 72), 7, "vipDaily_turnEff_", {startIdx=0,scale=1,delay=0.1,isblend=true,anchorCcp=ccp(0.5, 0.5),blendInfo={GL_SRC_ALPHA,GL_ONE},isOne=true,childNum=3,isRemove=true})
                    end
                    
                    self:initBox()
                end
            end 
            self.changeTimer=CCDirector:sharedDirector():getScheduler():scheduleScriptFunc(changeShowFunc,self.changeInterval,false)
        end
    end
end

function vipDetailDialog:initBox()
	if self.node1 then
        self.node1:removeFromParentAndCleanup(true)
        self.node1=nil
    end
    self.node1 = CCNode:create()
    self.bgLayer:addChild(self.node1,2)

    local cfg={}
    if base.heroSwitch==1 and base.vipshop==1 then
        cfg = vipVoApi:getVipCfgByVip(self.lastSelected)
    end

    if SizeOfTable(cfg) <2 then
  		local vipBgSprie=CCSprite:createWithSpriteFrameName("vipDaily_boxBg.png")
        vipBgSprie:setAnchorPoint(ccp(0,0))
        vipBgSprie:setPosition(ccp(5,80))	              	
        self.node1:addChild(vipBgSprie,1)

        local titleLb = GetTTFLabel(getlocal("vipDailyRewardTitle"),G_getLS(22,18))
        titleLb:setAnchorPoint(ccp(0,1))
        titleLb:setPosition(ccp(20,vipBgSprie:getContentSize().height - 5))
        titleLb:setColor(G_ColorYellow)
        vipBgSprie:addChild(titleLb)

        local redlineXSize = 40
        local iconPos1 = 5

        local realCost = CCSprite:createWithSpriteFrameName("IconGold.png")
        realCost:setAnchorPoint(ccp(0.5,0.5))
        realCost:setPosition(vipBgSprie:getContentSize().width-85-10,vipBgSprie:getContentSize().height/2+15+10)
		vipBgSprie:addChild(realCost)

		local realPriceLb = GetTTFLabel(vipVoApi:dailyVipBoxPrice( self.lastSelected+1 ),G_textSize)
        realPriceLb:setAnchorPoint(ccp(0,0.5))
        realPriceLb:setPosition(ccp(realCost:getPositionX() + realCost:getContentSize().width/2,vipBgSprie:getContentSize().height/2+15+10))
        vipBgSprie:addChild(realPriceLb)
        realPriceLb:setColor(G_ColorRed)


        local redLine = CCSprite:createWithSpriteFrameName("redline.jpg")
        redLine:setAnchorPoint(ccp(0,0.5))
        redLine:setScaleX((realPriceLb:getContentSize().width + 10)/redLine:getContentSize().width)
        redLine:setPosition(ccp(realPriceLb:getPositionX()  - 5 ,vipBgSprie:getContentSize().height/2 + 15+10))
        vipBgSprie:addChild(redLine)

        local dazheCost = CCSprite:createWithSpriteFrameName("IconGold.png")
        dazheCost:setAnchorPoint(ccp(0.5,0.5))
        dazheCost:setPosition(vipBgSprie:getContentSize().width-95,vipBgSprie:getContentSize().height/2 - 10+10)
        vipBgSprie:addChild(dazheCost)

        local dazhePriceLb = GetTTFLabel(0,G_textSize)
        dazhePriceLb:setAnchorPoint(ccp(0,0.5))
        dazhePriceLb:setPosition(dazheCost:getPositionX() + dazheCost:getContentSize().width/2 ,vipBgSprie:getContentSize().height/2- 10+10)
        vipBgSprie:addChild(dazhePriceLb)

        local reward=FormatItem(vipVoApi:vipDailyReward(self.lastSelected+1))

        local function callback()
            require "luascript/script/game/scene/gamedialog/vipDialog/vipRewardSmallDialog"
            local sd=vipRewardSmallDialog:new()
            sd:init(true,true,self.layerNum+1,getlocal("vipDailyRewardTitle"),"vipSmallDialogBg.png",CCSizeMake(550,570),CCRect(265, 230, 1, 1),reward)
        end
        local boxIconTb = {"vipDaily_sliverBox.png","vipDaily_goldBox.png"}
        local boxBg=GetButtonItem(boxIconTb[1],boxIconTb[1],boxIconTb[1],callback,nil,nil,nil)
        local boxMenu=CCMenu:createWithItem(boxBg)
        boxMenu:setAnchorPoint(ccp(0,0.5))
        boxMenu:setPosition(ccp(60,vipBgSprie:getContentSize().height/2-25))
        boxMenu:setTouchPriority(-(self.layerNum-1)*20-2)
        vipBgSprie:addChild(boxMenu)

        local lookLb = GetTTFLabel(getlocal("activity_chunjiepansheng_click_kan"),G_getLS(20,16))
		lookLb:setAnchorPoint(ccp(0,0))
		lookLb:setPosition(ccp(5,5))
		lookLb:setColor(ccc3(187,167,131))
        vipBgSprie:addChild(lookLb)

        local state = vipVoApi:haveReceiveDailyVip( self.lastSelected )

        local function onConfirmSell()

        	PlayEffect(audioCfg.mouseClick)
        	if vipVoApi:vipDailyLevelVIP( self.lastSelected+1 ) > playerVoApi:getVipLevel() then
                smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("vip_tequanlibao_tip1"),30)
                do  return end
            end

            if state == 2 or state==3 then
            	smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("get_prop_error1"),30)
              	do  return end
            end

          	local function goumaiOrLingquCallback( )
                local libaoReward = FormatItem(vipVoApi:vipDailyReward(self.lastSelected+1))
                  
                for k,v in pairs(libaoReward) do
	                  	if v.type == "h" then
	                        heroVoApi:addSoul(v.key,v.num)
	                    else
	                        G_addPlayerAward(v.type,v.key,v.id,v.num,nil,true)
	                    end
                end
                G_showRewardTip(libaoReward)

                smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("receivereward_received_success"),30)
                self:initBox()
                G_dadian2("ac_vipdaily_clk",1)
            end
            if state == 0 then
            	local vipDailyReceiveTb = vipVoApi:getVipDailyReceiveTb( )
            	local rewardTb = vipDailyReceiveTb.v
                local index
                for k,v in pairs(rewardTb) do
                  	if v[1] == self.lastSelected then
                  		index = k
                  	end
                end
            	vipVoApi:socketHelperVipDaily(goumaiOrLingquCallback,index)
            end
        end
        local str=getlocal("daily_scene_get")

        if state == 0 then
            local okItem=GetButtonItem("common_cb_btn.png","common_cb_btnDown.png","common_cb_btnDown.png",onConfirmSell,nil,str,G_t10)
            local okBtn=CCMenu:createWithItem(okItem)
	        okBtn:setTouchPriority(-(self.layerNum-1)*20-7)
	        okBtn:setAnchorPoint(ccp(1,0.5))
	        okBtn:setPosition(vipBgSprie:getContentSize().width-85,25)
	        okItem:setScale(0.8)
	        vipBgSprie:addChild(okBtn)
        else
          	local grayBtn=GraySprite:createWithSpriteFrameName("common_cy_btn.png")
	    	grayBtn:setAnchorPoint(ccp(1,0.5))
	    	grayBtn:setScale(0.8)
            grayBtn:setPosition(vipBgSprie:getContentSize().width-30,25)
	        vipBgSprie:addChild(grayBtn)
	        local haveRewardLb = GetTTFLabel(getlocal("activity_hadReward"),G_t10)
      		haveRewardLb:setAnchorPoint(ccp(0.5,0.5))
      		haveRewardLb:setPosition(grayBtn:getContentSize().width/2,grayBtn:getContentSize().height/2)
          	grayBtn:addChild(haveRewardLb)
        end
	end

	if base.heroSwitch==1 and base.vipshop==1 then
        local cfg = vipVoApi:getVipCfgByVip(self.lastSelected)
        if cfg and SizeOfTable(cfg) > 0 then
	        for k,v in pairs(cfg) do
	            local function touch(hd,fn,idx)
	            end

                local vipBgSprie = CCSprite:createWithSpriteFrameName("vipDaily_boxBg.png")
                vipBgSprie:setAnchorPoint(ccp(0, 0))
                if SizeOfTable(cfg) == 1 then
                    vipBgSprie:setPosition(ccp(G_VisibleSizeWidth - vipBgSprie:getContentSize().width - 25, 80))
                elseif k == 2 then
                    vipBgSprie:setPosition(ccp(G_VisibleSizeWidth - vipBgSprie:getContentSize().width - 25, 80))
                else
                    vipBgSprie:setPosition(ccp(5, 80))
                end
                self.node1:addChild(vipBgSprie, 1)

                local reward = FormatItem(v.reward) or {}
                local str = reward[1].name

                local titleLb = GetTTFLabel(str, G_getLS(22, 18))
                titleLb:setAnchorPoint(ccp(0, 1))
                titleLb:setPosition(ccp(20, vipBgSprie:getContentSize().height - 5))
                titleLb:setColor(G_ColorYellow)
                vipBgSprie:addChild(titleLb)

                local reward2 = FormatItem(v.contect) or {}

                local function callback()
                    require "luascript/script/game/scene/gamedialog/vipDialog/vipRewardSmallDialog"
                    local sd = vipRewardSmallDialog:new()
                    sd:init(true, true, self.layerNum + 1, str, "vipSmallDialogBg.png", CCSizeMake(550, 570),CCRect(265, 230, 1, 1), reward2)
                end
                local boxIconTb = { "vipDaily_sliverBox.png", "vipDaily_goldBox.png" }
                if SizeOfTable(cfg) == 1 then
                    k = 2
                end
                local boxBg = GetButtonItem(boxIconTb[k], boxIconTb[k], boxIconTb[k], callback, nil, nil, nil)
                local boxMenu = CCMenu:createWithItem(boxBg)
                boxMenu:setAnchorPoint(ccp(0, 0.5))
                boxMenu:setPosition(ccp(60, vipBgSprie:getContentSize().height / 2 - 25))
                boxMenu:setTouchPriority(-(self.layerNum - 1) * 20 - 2)
                vipBgSprie:addChild(boxMenu)

                local lookLb = GetTTFLabel(getlocal("activity_chunjiepansheng_click_kan"), G_getLS(20, 16))
                lookLb:setAnchorPoint(ccp(0, 0))
                lookLb:setPosition(ccp(5, 5))
                lookLb:setColor(ccc3(187, 167, 131))
                vipBgSprie:addChild(lookLb)

	            local function onConfirmSell()
	                -- if self.tvDetail:getIsScrolled()==true then
	                --   do return end
	                -- end
	                PlayEffect(audioCfg.mouseClick)
	                if v.vip > playerVoApi:getVipLevel() then
						smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("vip_tequanlibao_tip1"),30)
						do  return end
	                end

	                if playerVoApi:getGems()<v.price then
	                	GemsNotEnoughDialog(nil,nil,v.price-playerVoApi:getGems(),self.layerNum+1,v.price)
	                else

						-- 购买或领取礼包
						local function goumaiOrLingquCallback(fn,data)
							local ret,sData=base:checkServerData(data)
							if ret==true then
								local libaoReward = FormatItem(v.reward) or {} 
								for k,v in pairs(libaoReward) do
									G_addPlayerAward(v.type,v.key,v.id,v.num,nil,true)
								end
								G_showRewardTip(libaoReward)

								if v.price==0 then
									smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("receivereward_received_success"),30)
								else
									smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("vip_tequanlibao_goumai_success"),30)
								end
							
								playerVoApi:setValue("gems",playerVoApi:getGems()-v.price)
								vipVoApi:InsertVf(v.id)
								-- if v.price == 0 then
								--    local vf = vipVoApi:getVf(vf)
								--     for k,v in pairs(vf) do
								--       vipVoApi:setRealReward(v)
								--     end 
								-- else
								-- 	vipVoApi:setLiBaoFlag(self.lastSelected+1,true)
								-- end
								local vf = vipVoApi:getVf(vf)
								for k,v in pairs(vf) do
									vipVoApi:setRealReward(v)
								end 
								if v.price ~=0 then
									vipVoApi:setLiBaoFlag(self.lastSelected+1,true)
								end
								self:initBox()
							end
							
						end

						if v.price~=0 then -- 购买礼包时候的确认弹板

							local rewardInfo=FormatItem(v.reward) or {}
							local strReward =  rewardInfo[1].name
							local function confirm()
								socketHelper:vipgiftLingquOrGoumai(v.id,goumaiOrLingquCallback)
							end
							smallDialog:showSureAndCancle("PanelHeaderPopup.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),confirm,getlocal("dialog_title_prompt"),getlocal("island_sureBuy",{v.price,strReward}),nil,self.layerNum+1)
						else 
							socketHelper:vipgiftLingquOrGoumai(v.id,goumaiOrLingquCallback)
						end
	                  	
	            	end
	                       
	        	end
				local okItem
				local str=getlocal("buy")
				if v.price==0 then
					str=getlocal("daily_scene_get")
				end

				local btnIconName1 = "common_cb_btn.png"
				local btnIconName2 = "common_cb_btnDown.png"
				if SizeOfTable(cfg) == 1 or k==2 then
					btnIconName1 = "common_cy_btn.png"
					btnIconName2 = "common_cy_btnDown.png"
				end

				if v.vip<= playerVoApi:getVipLevel() then
					okItem=GetButtonItem(btnIconName1,btnIconName2,btnIconName2,onConfirmSell,nil,str,G_t10)
				else
					okItem=GetButtonItem(btnIconName1,btnIconName2,btnIconName2,onConfirmSell,nil,str,G_t10)
				end

				if v.price~=0 then
                    local function changeFunc()
                        self.changeTS = base.serverTime
                        local temp = self.showDrawFlag
                        self.showDrawFlag = temp == 0 and 1 or 0

                        G_addOneEff(self.bgLayer, ccp(G_VisibleSizeWidth - 25 - 149, 80 + 72), 7, "vipDaily_turnEff_", {startIdx=0,scale=1,delay=0.1,isblend=true,anchorCcp=ccp(0.5, 0.5),blendInfo={GL_SRC_ALPHA,GL_ONE},isOne=true,childNum=3,isRemove=true})
    
                        self:initBox()
                    end
                    if self.isMaxVip == true then -- 切换按钮
                        G_addSp(vipBgSprie, ccp(G_getW(vipBgSprie)-5, G_getH(vipBgSprie)-5), "newUI_replaceFlag.png", {anchorCcp=ccp(1, 1), touchNum=7, callFun=changeFunc, layerNum=self.layerNum, childNum=3})
                    end
                    if self.isMaxVip == true and self.showDrawFlag == 0 then -- 展示抽奖的
                        local function showDrawSD()
                            -- 当前的vip等级不够
                            if v.vip > playerVoApi:getVipLevel() then
                                G_showTipsDialog(getlocal("svip_lb_levelLimit"))
                                do return end
                            end

                            vipVoApi:showSVIPDrawDialog(self.layerNum+1)
                        end
                        local drawBg = G_addSp_noPlist(vipBgSprie, "boatImage/newUI/newVip_draw.jpg", getCenterPoint(vipBgSprie), {anchorCcp=ccp(0.5, 0.5), touchNum=6, callFun=showDrawSD, layerNum=self.layerNum, childNum=0})
                        G_addLb(drawBg, ccp(10, G_getH(drawBg)-15), getlocal("svip_lb_draw"), G_getLS(20, 18), {anchorCcp=ccp(0,0.5), fColor=ccc3(243, 209, 92)})
                    else
                        local redlineXSize = 40
                        local iconPos1 = 5
    
                        local realCost = CCSprite:createWithSpriteFrameName("IconGold.png")
                        realCost:setAnchorPoint(ccp(0.5,0.5))
                        realCost:setPosition(vipBgSprie:getContentSize().width-85-10,vipBgSprie:getContentSize().height/2+15+10)
                        vipBgSprie:addChild(realCost)
    
                        local realPriceLb = GetTTFLabel(v.realPrice,G_textSize)
                        realPriceLb:setAnchorPoint(ccp(0,0.5))
                        realPriceLb:setPosition(ccp(realCost:getPositionX() + realCost:getContentSize().width/2,vipBgSprie:getContentSize().height/2+15+10))
                        vipBgSprie:addChild(realPriceLb)
                        realPriceLb:setColor(G_ColorRed)
    
    
                        local redLine = CCSprite:createWithSpriteFrameName("redline.jpg")
                        redLine:setAnchorPoint(ccp(0,0.5))
                        redLine:setScaleX((realPriceLb:getContentSize().width + 10)/redLine:getContentSize().width)
                        redLine:setPosition(ccp(realPriceLb:getPositionX()  - 5 ,vipBgSprie:getContentSize().height/2 + 15+10))
                        vipBgSprie:addChild(redLine)
            
    
                        local dazheCost = CCSprite:createWithSpriteFrameName("IconGold.png")
                        dazheCost:setAnchorPoint(ccp(0.5,0.5))
                        dazheCost:setPosition(vipBgSprie:getContentSize().width-95,vipBgSprie:getContentSize().height/2 - 10+10)
                        vipBgSprie:addChild(dazheCost)
    
                        local dazhePriceLb = GetTTFLabel(v.price,G_textSize)
                        dazhePriceLb:setAnchorPoint(ccp(0,0.5))
                        dazhePriceLb:setPosition(dazheCost:getPositionX() + dazheCost:getContentSize().width/2 ,vipBgSprie:getContentSize().height/2- 10+10)
                        vipBgSprie:addChild(dazhePriceLb)
    
    
                        if vipVoApi:getlibaoFlag(self.lastSelected+1) == false then
                            local okBtn=CCMenu:createWithItem(okItem)
                            okBtn:setTouchPriority(-(self.layerNum-1)*20-7)
                            okBtn:setAnchorPoint(ccp(1,0.5))
                            okItem:setScale(0.8)
                            okBtn:setPosition(vipBgSprie:getContentSize().width-85,25)
                            vipBgSprie:addChild(okBtn)
                        else
                            local grayBtn=GraySprite:createWithSpriteFrameName(btnIconName1)
                            grayBtn:setAnchorPoint(ccp(1,0.5))
                            grayBtn:setScale(0.8)
                            grayBtn:setPosition(vipBgSprie:getContentSize().width-30,25)
                            vipBgSprie:addChild(grayBtn)
                            local haveRewardLb = GetTTFLabel(getlocal("activity_hadReward"),G_t10)
                            haveRewardLb:setAnchorPoint(ccp(0.5,0.5))
                            haveRewardLb:setPosition(grayBtn:getContentSize().width/2,grayBtn:getContentSize().height/2)
                            grayBtn:addChild(haveRewardLb)
                        end
                    end
				else
					local okBtn=CCMenu:createWithItem(okItem)
					okBtn:setTouchPriority(-(self.layerNum-1)*20-7)
					okBtn:setAnchorPoint(ccp(1,0.5))
					okItem:setScale(0.8)
					okBtn:setPosition(vipBgSprie:getContentSize().width-85,25)
					vipBgSprie:addChild(okBtn)
				end
	        end 
        elseif self.isMaxVip == true then
            local function touch(hd,fn,idx)
            end

            local vipBgSprie = CCSprite:createWithSpriteFrameName("vipDaily_boxBg.png")
            vipBgSprie:setAnchorPoint(ccp(0, 0))
            vipBgSprie:setPosition(ccp(G_VisibleSizeWidth - vipBgSprie:getContentSize().width - 25, 80))
            self.node1:addChild(vipBgSprie, 1)

            local function showDrawSD()
                -- 当前的vip等级不够
                if self.lastSelected > playerVoApi:getVipLevel() then
                    G_showTipsDialog(getlocal("svip_lb_levelLimit"))
                    do return end
                end

                vipVoApi:showSVIPDrawDialog(self.layerNum+1)
            end
            local drawBg = G_addSp_noPlist(vipBgSprie, "boatImage/newUI/newVip_draw.jpg", getCenterPoint(vipBgSprie), {anchorCcp=ccp(0.5, 0.5), touchNum=6, callFun=showDrawSD, layerNum=self.layerNum, childNum=0})
            G_addLb(drawBg, ccp(10, G_getH(drawBg)-15), getlocal("svip_lb_draw"), G_getLS(20, 18), {anchorCcp=ccp(0,0.5), fColor=ccc3(243, 209, 92)})
	    end
    end
end

function vipDetailDialog:showVipDetail(init,idx)
	if init == true then
		local vipLevel=playerVoApi:getVipLevel()
		idx = vipLevel
	elseif self and self.tv and self.tv:getIsScrolled()==true then
		do
			return
		end
	end

	if idx then
		if self.tvDetail then
			self.tvDetail:reloadData()
		else
			local function callBackDetail(...)
				return self:eventHandlerDetail(...)
			end
			local hdDetail= LuaEventHandler:createHandler(callBackDetail)
			local tvHeight = G_VisibleSizeHeight-self.startHeight-250
			self.tvDetail=LuaCCTableView:createWithEventHandler(hdDetail,CCSizeMake(G_VisibleSizeWidth,tvHeight),nil)
			self.tvDetail:setTableViewTouchPriority(-(self.layerNum-1)*20-6)
			self.tvDetail:setAnchorPoint(ccp(0,0))
			self.tvDetail:setPosition(ccp(0,G_VisibleSizeHeight - self.startHeight-tvHeight))
			self.bgLayer:addChild(self.tvDetail)
			-- self.tvDetail:setMaxDisToBottomOrTop(80)
		end
	end
end

function vipDetailDialog:eventHandlerDetail(handler,fn,idx,cel)
	if fn=="numberOfCellsInTableView" then
		if self.lastSelected ~= nil then
		   return 1
		end
		return 0
	elseif fn=="tableCellSizeForIndex" then
		local cellHeight,data=self:getCellHeight(self.lastSelected)
		cellHeight = 50*SizeOfTable(data)
		-- cellHeight = self.tvHeight-10
		return CCSizeMake(G_VisibleSizeWidth,cellHeight)
	elseif fn=="tableCellAtIndex" then
		local cell=CCTableViewCell:new()
		cell:autorelease()
		 
		local detailY
		local cellWidth = self.bgLayer:getContentSize().width
 
		local cellHeight,data=self:getCellHeight(self.lastSelected)
		local cellHeight = 50
		local cellNum = SizeOfTable(data)
		 
		for k,v in pairs(data) do
			local str = ""
			local color --文字颜色
			local value -- 文本替换value
			local beforeValue  -- 上一个vip的值
			local add   --文字后面需要增加的符号，如%
			if type(v) == "table" and v[1] then
				str = v[1]
				if v[2] then
					color = v[2]
				end
			   
				if v[3] then
					value = v[3]
				end
 
				if v[4] then
					beforeValue = v[4]
				end
 
				if v[5] then
					add = v[5]
				end
			else
				str = v
			end
			local labelW=320
			if G_getCurChoseLanguage()=="ar" then
				labelW=300
			end
 
			local gap = 40
			local vipLabel=GetTTFLabelWrap(str,G_getLS(18,14),CCSizeMake(labelW, 0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop)
			vipLabel:setAnchorPoint(ccp(0,0.5))
			cell:addChild(vipLabel,1)
			vipLabel:setPosition(ccp(gap,cellHeight*(cellNum-k)+cellHeight/2))
			if color then
				vipLabel:setColor(color)
			end
 
			local function touch( )
			end
			local detailBg = LuaCCScale9Sprite:createWithSpriteFrameName("newVip_yhBg.png",CCRect(4, 15, 1, 1),touch)--detailBg.png
			detailBg:setContentSize(CCSizeMake(612,cellHeight))--cellWidth-gap*2
			-- detailBg:setAnchorPoint(ccp(0.5,0))
			-- detailBg:setPosition(ccp(self.bgLayer:getContentSize().width/2,cellHeight*(cellNum-k)))
			detailBg:setAnchorPoint(ccp(0,0))
			detailBg:setPosition(ccp(0,cellHeight*(cellNum-k)))--gap-10
			cell:addChild(detailBg)
 
			if k%2 ~= 0 then
				detailBg:setVisible(false)
			end
 
 
 
			if value then
				local value = GetTTFLabel(add == nil and value or value..add,G_textSize)
				cell:addChild(value)
				value:setAnchorPoint(ccp(1,0.5))
				value:setPosition(ccp(cellWidth - 190,cellHeight*(cellNum-k)+cellHeight/2))
			end
 
			if value and beforeValue then
				if beforeValue < value then
					local addIcon = CCSprite:createWithSpriteFrameName("newVip_add_dailyVip.png")
					cell:addChild(addIcon)
					addIcon:setAnchorPoint(ccp(0,0.5))
					addIcon:setPosition(ccp(cellWidth - addIcon:getContentSize().width - 10-40, cellHeight*(cellNum-k)+cellHeight/2))
					local addValue = value - beforeValue
					local addValueLabel = GetTTFLabel(add == nil and "+"..addValue or "+"..addValue..add,G_textSize)
					cell:addChild(addValueLabel)
					addValueLabel:setColor(G_ColorGreenLine)
					addValueLabel:setAnchorPoint(ccp(1,0.5))
					addValueLabel:setPosition(ccp(cellWidth - 21 -55,cellHeight*(cellNum-k)+cellHeight/2))
				elseif beforeValue > value then
					local decIcon = CCSprite:createWithSpriteFrameName("newVip_dec_dailyVip.png")
					cell:addChild(decIcon)
					decIcon:setAnchorPoint(ccp(0,0.5))
					decIcon:setPosition(ccp(cellWidth - decIcon:getContentSize().width - 10 - 40, cellHeight*(cellNum-k)+cellHeight/2))
					local decValue = beforeValue - value
					local decValueLabel = GetTTFLabel(add == nil and "-"..decValue or "-"..decValue..add,G_textSize)
					cell:addChild(decValueLabel)
					decValueLabel:setColor(G_ColorRed)
					decValueLabel:setAnchorPoint(ccp(1,0.5))
					decValueLabel:setPosition(ccp(cellWidth - 21 - 55,cellHeight*(cellNum-k)+cellHeight/2))
				end
			end
		 
		   -- detailY = detailY - vipLabel:getContentSize().height - 13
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

function vipDetailDialog:getCellHeight(idx)
    local num,strData
    if self.heightTab[idx+1] then
        num=self.heightTab[idx+1].num
        strData=self.heightTab[idx+1].data
    else
        self.heightTab[idx+1]={}
        local function getVipLocal(str,value,prop,idxProp)
            if prop==nil then prop=0 end
        	if idxProp==nil then idxProp=0 end
			if value then
				return getlocal(str,{Split(value,",")[idx+1+idxProp]+prop})
			end
            return getlocal(str)
        end

        local function getVipValue(value,prop,idxProp)
            if prop==nil then prop=0 end
            if idxProp==nil then idxProp=0 end
            local before --上一级的值
            local now = 0 --当前vip的值
            if value then
                local valueArr = type(value) == "string" and Split(value,",") or value
                if valueArr then
					now = valueArr[idx+1+idxProp]+prop
					if idx > 0 then
						before = valueArr[idx+idxProp]+prop
					end
                end
            end
            return {now,before}
        end

        local data={}
        local valueTab

        if idx > 0 then
        	table.insert(data,{getVipLocal("VIPStr8",playerCfg.gem4vip,0,-1), G_ColorGreenLine})
        end

        -- vip14、15 加属性 先手值 带兵量
        if idx >= 14 then
        	for attKey, cfg in pairs(playerCfg.vipAttr) do
        		valueTab = getVipValue(cfg)
        		if valueTab[1] and valueTab[1] > 0 then
        			local add = nil
        			local multNum = G_getPropertyMultipleValue(attKey)
        			local attKeyStr = getlocal("superEquip_attUp_"..attKey)
			        if multNum > 1 then
			        	add = "%"
			        	valueTab[1] = valueTab[1] * 100
			        	if valueTab[2] and valueTab[2] > 0 then
			        		valueTab[2] = valueTab[2] * 100
			        	end
			        end
			        if attKey ~= "first" and attKey ~= "add" and attKey ~= "pickaxeCom" and attKey ~= "mRefresh" and attKey ~= "tenderCom" then
			        	attKeyStr = getlocal("vipLevel_addAttrHead") .. attKeyStr
			        elseif attKey == "add" then
			        	attKeyStr = getlocal("player_boom_troops_name")
			        end
	        		table.insert(data,{attKeyStr,nil,valueTab[1],valueTab[2],add})
	        	end
        	end
        end

        if idx == 0 then
            table.insert(data,{getlocal("newVIPStr3"),nil,0})
        elseif idx > 0 then
            valueTab  = getVipValue(playerCfg.vipProuceQueue,-1)
            table.insert(data,{getlocal("newVIPStr3"),nil,valueTab[1],valueTab[2]})
        end
        valueTab = getVipValue(playerCfg.vip4DailyBuyEnergyQueue)
        table.insert(data,{getlocal("newVIPStr4"),nil,valueTab[1],valueTab[2]})

        if idx == 0 then
            table.insert(data,{getlocal("newVIPStr6"),nil,0})
        elseif idx > 0 then
            valueTab = getVipValue(playerCfg.vip4BuildQueue)
            table.insert(data,{getlocal("newVIPStr6"),nil,valueTab[1]-2,idx > 1 and (valueTab[2]-2) or 0})
        end
        valueTab = getVipValue(playerCfg.actionFleets)
        table.insert(data,{getlocal("newVIPStr7"),nil,valueTab[1],valueTab[2]})

        if eliteChallengeCfg and base.ifAccessoryOpen==1 then
            if eliteChallengeCfg.resetNum and eliteChallengeCfg.resetNum[idx+1] then
                local ecResetNum=eliteChallengeCfg.resetNum[idx+1]
                if ecResetNum and ecResetNum>0 then
                    local before = idx > 0 and eliteChallengeCfg.resetNum[idx] or 0
                    table.insert(data,{getlocal("newVIPStr10"),nil,ecResetNum,before})
                end
            end
        end

        if arenaCfg and base.ifMilitaryOpen==1 then
            local key = "vip"..idx
            local num =arenaCfg.buyChallengingTimes[key]
            local before = arenaCfg.buyChallengingTimes["vip"..(idx - 1)]
            if base.ma==1 then
                num = arenaCfg.buyChallengingTimes2[key]
                before = arenaCfg.buyChallengingTimes2["vip"..(idx - 1)]
            end
            table.insert(data,{getlocal("newVIPStr11"),nil,num,before})
        end

         --vip相关的其他配置
         -- vipRelatedCfg={
         --     createAllianceGems={1,0},   --vip1以上:用金币建立军团免费
         --     addCreateProps={2,6},       -- vip2以上:装置车间增加可制作物品：5种中型资源开采，急速前行
         --     raidEliteChallenge={4,1},   --vip4以上:自动扫荡补给线
         --     freeSeniorLotteryNum={5,1}, --vip5以上:高级抽奖每日免费一次
         --     protectResources={7,2},     --vip7以上:仓库资源保护量加倍*2
         --     donateAddNum={9,2},         --vip9以上:每日捐献次数上限增加2次
         -- },
        local vipRelatedCfg=playerCfg.vipRelatedCfg or {}
        local createAllianceGems=vipRelatedCfg.createAllianceGems or {}
        local addCreateProps=vipRelatedCfg.addCreateProps or {}
        local raidEliteChallenge=vipRelatedCfg.raidEliteChallenge or {}
        local freeSeniorLotteryNum=vipRelatedCfg.freeSeniorLotteryNum or {}
        local protectResources=vipRelatedCfg.protectResources or {}
        local donateAddNum=vipRelatedCfg.donateAddNum or {}
        local reportLockNum = vipRelatedCfg.lockmailNum or {}
        local vipPrivilegeSwitch=base.vipPrivilegeSwitch or {}
        if idx==1 then
        	table.insert(data,getlocal("VIPStr29"))
        end
         
        --创建军团不花金币
        if vipPrivilegeSwitch.vca==1 then
            if createAllianceGems[1] and idx==createAllianceGems[1] then
                table.insert(data,getlocal("VIPStr12"))
            end
        end
        -- vip 增加战斗经验
        if vipPrivilegeSwitch.vax==1 then
            if playerCfg.vipForAddExp[idx+1] and playerCfg.vipForAddExp[idx+1]>0 then
                local before = idx > 0 and playerCfg.vipForAddExp[idx] or 0
                table.insert(data,{getlocal("newVIPStr13"),nil,playerCfg.vipForAddExp[idx+1]*100,before * 100,"%"})
            end
        end
        --装置车间增加可制造物品
        if vipPrivilegeSwitch.vap==1 then
            if idx==addCreateProps[1] then
                table.insert(data,getlocal("VIPStr14"))
            end
        end
        --配件合成概率提高
        if vipPrivilegeSwitch.vea==1 then
            if playerCfg.vipForEquipStrengthenRate[idx+1] and playerCfg.vipForEquipStrengthenRate[idx+1]>0 then
                local before = idx > 0 and playerCfg.vipForEquipStrengthenRate[idx] or 0
                table.insert(data,{getlocal("newVIPStr15"),nil,playerCfg.vipForEquipStrengthenRate[idx+1]*100, before * 100,"%"})
            end
        end
        --精英副本扫荡
        if vipPrivilegeSwitch.vec==1 then
            if idx==raidEliteChallenge[1] and base.ifAccessoryOpen==1 then
                table.insert(data,getlocal("VIPStr16"))
            end
        end
        --高级抽奖每日免费1次
        if vipPrivilegeSwitch.vfn==1 then
            if idx==freeSeniorLotteryNum[1] then
                local str = getlocal("VIPStr17")
                if base.harmonyversion == 1 then
                	str = getlocal("harmony_VIPStr17")
                elseif G_getBHVersion()==2 then
                	str = getlocal("newVIPStr17")
                end
                table.insert(data,str)
            end
        end
         --仓库保护资源量
        if vipPrivilegeSwitch.vps==1 then
            if idx==protectResources[1] then
                table.insert(data,getlocal("VIPStr18"))
            end
        end
        --每日捐献次数上限
        if vipPrivilegeSwitch.vdn==1 then
            if idx==donateAddNum[1] and base.isAllianceSkillSwitch==1 then
                local addNum=donateAddNum[2]
                if addNum>0 then
                    table.insert(data,{getlocal("newVIPStr19"),nil,addNum})
                end
            end
        end
        local productTankSpeed=playerCfg.productTankSpeed[idx+1]
        if productTankSpeed>0 then
            local productTankSpeedStr = productTankSpeed*100
            local before = idx > 0 and  playerCfg.productTankSpeed[idx] or 0
            table.insert(data,{getlocal("newVIPStr20"),nil,productTankSpeedStr,before * 100, "%"})
        end

        local refitTankSpeed=playerCfg.refitTankSpeed[idx+1]
        if refitTankSpeed>0 then
            local refitTankSpeedStr = refitTankSpeed*100
            local before = idx > 0 and playerCfg.refitTankSpeed[idx] or 0
            table.insert(data,{getlocal("newVIPStr21"),nil,refitTankSpeedStr,before * 100, "%"})
        end

        local tecSpeed=playerCfg.tecSpeed[idx+1]
        if tecSpeed>0 then
            local tecSpeedStr = tecSpeed*100
            local before = idx > 0 and playerCfg.tecSpeed[idx] or 0
            table.insert(data,{getlocal("newVIPStr22"),nil,tecSpeedStr, before * 100, "%"})
        end

        local commandedSpeed=playerCfg.commandedSpeed[idx+1]
        if commandedSpeed>0 then
            local commandedSpeedStr = commandedSpeed*100
            local before = idx > 0 and playerCfg.commandedSpeed[idx] or 0
            table.insert(data,{getlocal("newVIPStr23"),nil,commandedSpeedStr,before * 100, "%"})
        end

        local marchSpeed=playerCfg.marchSpeed[idx+1]
        if marchSpeed>0 then
            local marchSpeedStr = marchSpeed*100
            local before = idx > 0 and playerCfg.marchSpeed[idx] or 0
            table.insert(data,{getlocal("newVIPStr24"),nil,marchSpeedStr,before * 100,"%"})
        end

        local warehouseStorage=playerCfg.warehouseStorage[idx+1]
        if warehouseStorage>0 then
            local warehouseStorageStr = warehouseStorage*100
            local before = idx > 0 and playerCfg.warehouseStorage[idx] or 0
            table.insert(data,{getlocal("newVIPStr25"),nil,warehouseStorageStr,before * 100, "%"})
        end

        if  playerCfg.vipRelatedCfg.allianceDuplicateNum[idx+1] and playerCfg.vipRelatedCfg.allianceDuplicateNum[idx+1] > 0 then
            table.insert(data,{getlocal("newVIPStr28"),nil,playerCfg.vipRelatedCfg.allianceDuplicateNum[idx+1]})
        end

        if  idx==playerCfg.vipRelatedCfg.storyLoss[1] then
            local storyLoss= playerCfg.vipRelatedCfg.storyLoss[2]*100
            table.insert(data,{getlocal("newVIPStr26"),nil,storyLoss,0,"%"})
        end
         
        if  idx==playerCfg.vipRelatedCfg.storyPhysical[1] then
            table.insert(data,getlocal("VIPStr27"))
        end

        if  idx>=9 and base.heroSwitch==1 and base.expeditionSwitch==1 then
            table.insert(data,{getlocal("newVIPStr30"),nil,2})
        end
         
        if elitePointVoApi and elitePointVoApi:getElitePointSwitch()==true then
            local canBuyNum = 0
            local before
            if elitePointCfg and elitePointCfg.commonCfg and elitePointCfg.commonCfg.resetNum then
                canBuyNum = elitePointCfg.commonCfg.resetNum[idx+1]
                before = idx > 0 and elitePointCfg.commonCfg.resetNum[idx] or nil
            end
            table.insert(data,{getlocal("newVIPStr31"),nil,canBuyNum,before})
        end
        --战报锁定
        if base.lockEmail == 1 then
            local before = 0
            for k1,v1 in pairs(reportLockNum) do
                if v1 and k1 == idx and v1 > 0 then
                    before = v1
                end
            end

            for k,v in pairs(reportLockNum) do
                if v and k == (idx+1) and v > 0 then
                    table.insert(data,{getlocal("report_lockWithVip"),nil,v,before})
                end
            end
        end

         --攻打叛军的体力购买次数
        if base.isRebelOpen==1 then
            local vipBuyLimit=rebelCfg.vipBuyLimit[idx+1]
            local before = 0
            if idx > 0 then
            	before = rebelCfg.vipBuyLimit[idx]
            else
            	before = vipBuyLimit
            end
            -- local vStr40=getVipLocal("VIPStr40",{vipBuyLimit},nil,nil,true)
            -- insertVipData(40,2,vipData,vStr40,nil,rebelCfg.vipBuyLimit)
            table.insert(data,{getlocal("VIPStrForRebel"),nil,vipBuyLimit,before})
        end
        
        --todo 装备探索关卡扫荡的Vip限制删掉
        -- if idx>=playerCfg.vipRelatedCfg.hchallengeSweepNeedVip and base.he==1 then
        --     local raidNum = hChallengeCfg.sweepNum
        --     local before = 0
        --     if idx > playerCfg.vipRelatedCfg.hchallengeSweepNeedVip then
        --        before = raidNum
        --     end
        --     table.insert(data,{getlocal("VIPStr35"),nil,raidNum,before})
        -- end
        if base.he==1 then
			local resetNum=hChallengeCfg.resetNum[idx+1]
			local before = 0
			if idx > 0 then
				before = hChallengeCfg.resetNum[idx]
			end
			table.insert(data,{getlocal("VIPStr36"),nil,resetNum,before})
        end

        if base.alien==1 and base.alienShopSwitch==1 then
            local vipBuyLimit=alienShopCfg.refreshCount4Vip[idx+1]
            local before = 0
            if idx > 0 then
            	before = alienShopCfg.refreshCount4Vip[idx]
            else
            	before = vipBuyLimit
            end
            table.insert(data,{getlocal("VIPStrForAlienShop"),nil,vipBuyLimit,before})
        end

        -- 免费加速
        if base.fs==1 then
            local vipLevel = idx
            local freeTime = playerVoApi:getFreeTime(vipLevel)
            vipLevel = (vipLevel-1)<0 and 0 or (vipLevel-1)
            local beforeTime = playerVoApi:getFreeTime(vipLevel)
            if freeTime>0 then
                if beforeTime<=0 then
                    beforeTime = freeTime
                end
                table.insert(data,{getlocal("VIPStr37"),nil,freeTime,beforeTime,"s"})
            end
        end

        -- 异星武器  
        if base.alienWeaponSwitch==1 then
            -- 掠夺次数
            local vipBuyLimit=alienWeaponTradingCfg.vip4RobNum[idx+1]
            local before = 0
            if idx > 0 then
            	before = alienWeaponTradingCfg.vip4RobNum[idx]
            else
            	before = vipBuyLimit
            end
            table.insert(data,{getlocal("alienWeapon_rob_num_for_vip"),nil,vipBuyLimit,before})

            -- 神秘探索
            vipBuyLimit=alienWeaponSecretSeaCfg.num[idx+1]
            before = 0
            if idx > 0 then
            	before = alienWeaponSecretSeaCfg.num[idx]
            else
            	before = vipBuyLimit
            end
            table.insert(data,{getlocal("alienWeapon_explore_num_for_vip"),nil,vipBuyLimit,before})
        end

        -- 超时空补给舰
        if base.tenderSwitch==1 then
            -- 任务栏数
            local vipBuyLimit=tenderCfg.main.taskPlace[idx]
            local before = 0
            if idx > 0 then
            	before = tenderCfg.main.taskPlace[idx-1]
            else
            	before = vipBuyLimit
            end
            table.insert(data,{getlocal("tender_task_slot_vip"),nil,vipBuyLimit,before})
        end

        if idx>=2 then
            table.insert(data,getlocal("VIPStrInclude",{idx-1}))
        end

        num = 0
        local vipCellLabel
        local labelW=320
        if G_getCurChoseLanguage()=="ar" then
            labelW=300
        end
        for k,v in pairs(data) do
            if type(v) == "table" and v[1] then
				vipCellLabel=GetTTFLabelWrap(v[1],G_textSize,CCSizeMake(labelW, 0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop)
				num=num+vipCellLabel:getContentSize().height + 13
            else
				vipCellLabel=GetTTFLabelWrap(v,G_textSize,CCSizeMake(labelW, 0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop)
				num=num+vipCellLabel:getContentSize().height + 13
            end
        end
        self.heightTab[idx+1].num= num
        self.heightTab[idx+1].data=data
        strData=data
    end
    return num,strData
end


function vipDetailDialog:refresh(tag,lastVipLevel)
	-- if self.bgLayer then
	-- 	self.bgLayer:removeFromParentAndCleanup(true)
	-- 	self.bgLayer=nil
	-- end
	-- self:init(self.layerNum,tag)
	local function getNewData(  )
        self:initBox()
    end

    if tag ==1 then
    	vipVoApi:refreshVipDailyData(getNewData)
    elseif tag ==2 then
    	vipVoApi:refreshVipDailyDataUpLevel(getNewData,lastVipLevel)
    end
end

function vipDetailDialog:tick()
  -- local dailyData = vipVoApi:getDailyVdata()
  -- local cdStr = G_getTimeStr((G_getWeeTs(dailyData[1])+24*60*60)-base.serverTime)
  -- if (G_getWeeTs(dailyData[1])+24*60*60)-base.serverTime < 0 and self.BoxCanRefresh == true then
  --   vipVoApi:zcRefresh()
  --   self.BoxCanRefresh = false
  --   if self.yhLb1 ~= nil and self.yhLb2 ~= nil then
  --     --self.yhLb1:setString(getlocal("vipYh_lb1",{dailyData[2]}))
  --     local viewDay = dailyData[2]
  --     if viewDay > #playerCfg.dailyVScore then
  --       viewDay = #playerCfg.dailyVScore
  --     end
  --     --self.yhLb2:setString(getlocal("vipYh_lb2",{playerCfg.dailyVScore[viewDay]}))
  --   end
    
  -- end
  -- if self ~= nil and self.cdLb ~= nil and self.showCdLb == true then
  --   self.cdLb:setString(cdStr)
  -- end
	-- if self.specialShowTb[3][1] =="vipDaily" and base.dailyvipOpen == 1 then
  --       local vipDailyReceiveTb = vipVoApi:getVipDailyReceiveTb()
  --       if G_isToday(vipDailyReceiveTb.t) == true then
            
  --       end
  --   end
end


function vipDetailDialog:dispose()
    if self.changeTimer~=nil then
        CCDirector:sharedDirector():getScheduler():unscheduleScriptEntry(self.changeTimer)
        self.changeTimer=nil
    end

    G_rj("boatImage/newUI/newVip_draw.jpg")

	self.yhLb1 = nil
	self.yhLb2 = nil
	self.bgLayer=nil
	self.parent=nil
	self.vipTitleHeight=nil
	self.selectedBgTb = nil
	self.heightTab=nil
	self.node1 = nil
end