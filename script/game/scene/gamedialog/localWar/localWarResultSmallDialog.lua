--区域战结算小面板
localWarResultSmallDialog=newSmallDialog:new()

--param allianceID: 获胜军团的ID
--param endTs: 战斗结束的时间
function localWarResultSmallDialog:new()
	local nc={}
	setmetatable(nc,self)
	self.__index=self
	return nc
end

function localWarResultSmallDialog:disposeOther()
    self.fundsLb=nil
	self.tv=nil
end

function localWarResultSmallDialog:initOtherParams(params)
	if params then
	    if params.winner then
	        self.winnerID = params.winner
	    end
	    if params.endTs then
	        self.endTs = params.endTs
	    end
	end
end

function localWarResultSmallDialog:initContent()
	if self.closeBtn then
		self.closeBtn:setVisible(false)
	end
	local winnerName
	if(localWarFightVoApi:getDefenderAlliance() and self.winnerID==localWarFightVoApi:getDefenderAlliance().id)then
		winnerName=localWarFightVoApi:getDefenderAlliance().name
	else
		for k,v in pairs(localWarFightVoApi:getAllianceList()) do
			if(v.id==self.winnerID)then
				winnerName=v.name
				break
			end
		end
	end
	local nameStr
	if(winnerName)then
		nameStr=getlocal("local_war_winner",{"【"..winnerName.."】"})
	else
		nameStr=getlocal("alliance_info_content")
	end
	local titleBkg = G_addSp(self.contentBg, ccp(self.conW*0.5, self.conH-130), "localWarNew_resultTitleBkg.png", {anchorCcp=ccp(0.5, 1)})
	G_addLb(titleBkg, G_getC(titleBkg), nameStr, G_getLS(20,18), {anchorCcp=ccp(0.5,0.5)})

	local bannerSp = G_addSp(self.contentBg, ccp(self.conW*0.5, self.conH-170), "localWarNew_resultBanner.png", {anchorCcp=ccp(0.5, 1)})
	G_addSp(bannerSp, ccp(100,90), "localWar_capital.png", {anchorCcp=ccp(0.5,0.5), scale=0.8})

	local occupyStr
	if(winnerName)then
		occupyStr=getlocal("local_war_occupied_time")..": "..G_getDataTimeStr((self.endTs or 0),true,true)
	else
		occupyStr=getlocal("local_war_occupied_time")..": "..getlocal("alliance_info_content")
	end
	G_addWrapLb(bannerSp, ccp(200,G_getH(bannerSp)*0.5+20), occupyStr, G_getLS(20,18), 220, {anchorCcp=ccp(0,0.5)})
	G_addWrapLb(bannerSp, ccp(200,G_getH(bannerSp)*0.5-20), getlocal("local_war_costTime",{GetTimeStr((self.endTs or 0) - localWarFightVoApi.startTime)}), G_getLS(20,18), 220, {anchorCcp=ccp(0,0.5)})

	local function nilFunc( ... )
	end
	local cityBg=LuaCCScale9Sprite:createWithSpriteFrameName("localWarNew_resultBkg.png",CCRect(20, 20, 10, 10),nilFunc)
	cityBg:setContentSize(CCSizeMake(self.dialogWidth - 20,190))
	cityBg:setPosition(ccp(self.dialogWidth/2,210))
	self.contentBg:addChild(cityBg)
	local baseIcon=CCSprite:createWithSpriteFrameName("localWar_baseUp.png")
	baseIcon:setScale(130/baseIcon:getContentSize().width)
	baseIcon:setPosition(ccp(130,210))
	self.contentBg:addChild(baseIcon)
	local cityInIcon=CCSprite:createWithSpriteFrameName("localWar_cityIn.png")
	cityInIcon:setScale(130/cityInIcon:getContentSize().width)
	cityInIcon:setPosition(ccp(self.dialogWidth/2,210))
	self.contentBg:addChild(cityInIcon)
	local cityOutIcon=CCSprite:createWithSpriteFrameName("localWar_cityOut.png")
	cityOutIcon:setScale(130/cityOutIcon:getContentSize().width)
	cityOutIcon:setPosition(ccp(self.dialogWidth - 130,210))
	self.contentBg:addChild(cityOutIcon)
	local baseNum,cityInNum,cityOutNum=0,0,0
	if(winnerName)then
		for cityID,cityVo in pairs(localWarFightVoApi:getCityList()) do
			if(cityVo.allianceID==self.winnerID)then
				if(cityVo.cfg.type==1)then
					baseNum=baseNum + 1
				elseif(cityVo.cfg.icon=="localWar_cityIn.png")then
					cityInNum=cityInNum + 1
				elseif(cityVo.cfg.icon=="localWar_cityOut.png")then
					cityOutNum=cityOutNum + 1
				end
			end
		end
	end
	local baseLb=GetTTFLabel("x"..baseNum,22)
	baseLb:setPosition(ccp(130,135))
	self.contentBg:addChild(baseLb)
	local cityInLb=GetTTFLabel("x"..cityInNum,22)
	cityInLb:setPosition(ccp(self.dialogWidth/2,135))
	self.contentBg:addChild(cityInLb)
	local cityOutLb=GetTTFLabel("x"..cityOutNum,22)
	cityOutLb:setPosition(ccp(self.dialogWidth - 130,135))
	self.contentBg:addChild(cityOutLb)
	local function onReport()
		localWarVoApi:showReportDialog(self.layerNum + 1)
		self:close()
	end
	local reportItem=GetButtonItem("newUI_btn4.png","newUI_btn4.png","newUI_btn4.png",onReport,1,getlocal("serverwarteam_record"),20)
	local reportBtn=CCMenu:createWithItem(reportItem)
	reportBtn:setTouchPriority(-(self.layerNum-1)*20-4)
	reportBtn:setPosition(ccp(150,60))
	self.contentBg:addChild(reportBtn)
	local function onConfirm()
		self:close()
	end
	local okItem=GetButtonItem("newUI_btn5.png","newUI_btn5.png","newUI_btn5.png",onConfirm,1,getlocal("confirm"),20)
	local okBtn=CCMenu:createWithItem(okItem)
	okBtn:setTouchPriority(-(self.layerNum-1)*20-4)
	okBtn:setPosition(ccp(self.dialogWidth - 150,60))
	self.contentBg:addChild(okBtn)
end

function localWarResultSmallDialog:dispose()
	if(localWarMapScene and localWarMapScene.isShow)then
		localWarMapScene:close()
	end
	localWarFightVoApi:clear()
end