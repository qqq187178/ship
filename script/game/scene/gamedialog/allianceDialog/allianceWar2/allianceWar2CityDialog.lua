allianceWar2CityDialog=newSmallDialog:new()

function allianceWar2CityDialog:new()
	local nc={}
	setmetatable(nc,self)
	self.__index=self
	base:addNeedRefresh(self)
	return nc
end

function allianceWar2CityDialog:disposeOther()
	base:removeFromNeedRefresh(self)
end

function allianceWar2CityDialog:initOtherParams(params)
	print("fj20fjdsfds......", params.hid, params.regroupHandler)
    if params then
        self.cityId = params.hid
        self.regroupHandler = params.regroupHandler
    end
end

function allianceWar2CityDialog:initContent()
	self.thisW = self.dialogWidth
	self.thisH = self.dialogHeight
	local cityID = self.cityId
	local callBack = self.regroupHandler

	G_addSp(self.contentBg, ccp(G_getW(self.contentBg)*0.5, G_getH(self.contentBg)), "allianceWarNew_banner_cj.png", {anchorCcp=ccp(0.5,1), childNum=0})
	
	local collectSpeed=allianceWar2Cfg.stronghold[cityID].winPoint
    local buffLv=0
    local collectBuff=0
    if allianceWar2VoApi:getBattlefieldUser() and allianceWar2VoApi:getBattlefieldUser().b3 then
        buffLv=tonumber(allianceWar2VoApi:getBattlefieldUser().b3)
        collectBuff=buffLv*allianceWar2Cfg.buffSkill.b3.per*100
    end

    local speedStr=getlocal("allianceWar2_collect_speed",{FormatNumber(collectSpeed*10*(collectBuff/100+1)).."/10s"})
    local buffStr=getlocal("allianceWar2_buff_effect",{collectBuff})
    if buffLv>=allianceWar2Cfg.buffSkill.b3.maxLv then
        buffStr=buffStr..getlocal("hero_honor_level_max")
    end
    local cdTimeStr=GetTimeStr(allianceWar2Cfg.cdTime)
    local regroupDesc=getlocal("allianceWar2_regroup_desc",{cdTimeStr})

    local speedLb=GetTTFLabelWrap(speedStr,22,CCSize(self.thisW-20,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
    speedLb:setAnchorPoint(ccp(0.5,0.5))
    speedLb:setPosition(ccp(self.thisW*0.5,330))
    self.contentBg:addChild(speedLb)

    local buffLb=GetTTFLabelWrap(buffStr,22,CCSize(self.thisW-20,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
    buffLb:setAnchorPoint(ccp(0.5,0.5))
    buffLb:setPosition(ccp(self.thisW*0.5,280))
    self.contentBg:addChild(buffLb)
    local descLb=GetTTFLabelWrap(regroupDesc,20,CCSize(self.thisW-30,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
    descLb:setPosition(ccp(self.thisW/2,160))
    self.contentBg:addChild(descLb)
    descLb:setColor(G_ColorEquipOrange)

    local function giveupHandler()
	    if G_checkClickEnable()==false then
	        do
	            return
	        end
	    else
	        base.setWaitTime=G_getCurDeviceMillTime()
	    end
	    PlayEffect(audioCfg.mouseClick)
	    
	    local function regroupCallback(fn,data)
	        local cresult,retTb=base:checkServerData(data)
	        if cresult==true then
	            --smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("allianceWar2_regroup_success"),30)
	            G_AllianceWarDialogTb["allianceWar2cityDialog"]=nil
	            self:close()
	            if callBack then
	                callBack()
	            end
	        end
	    end
	    local selfOid=allianceWar2VoApi:getSelfOid()
	    if selfOid and selfOid>0 then
	        socketHelper:alliancewarnewRegroup(selfOid,allianceWar2VoApi:getTargetCity(),regroupCallback)
	    end
	end
	local giveupItem=GetButtonItem("newUI_btn6.png","newUI_btn6.png","newUI_btn6.png",giveupHandler,1,getlocal("allianceWar2_giveup_stronghold"),22)
	local giveupMenu=CCMenu:createWithItem(giveupItem)
	giveupMenu:setPosition(ccp(self.thisW-120,60))
	giveupMenu:setTouchPriority(-(self.layerNum-1)*20-4)
	self.contentBg:addChild(giveupMenu)

	--加速采集，跳转
	local function speedupHandler()
	    if G_checkClickEnable()==false then
	        do
	            return
	        end
	    else
	        base.setWaitTime=G_getCurDeviceMillTime()
	    end
	    PlayEffect(audioCfg.mouseClick)
	    G_AllianceWarDialogTb["allianceWar2cityDialog"]=nil
	    self:close()
	    allianceWar2VoApi:showBufferDialog(self.layerNum+1)
	end
	local speedupItem=GetButtonItem("newUI_btn5.png","newUI_btn5.png","newUI_btn5.png",speedupHandler,2,getlocal("allianceWar2_speedup_collection"),22)
	local speedupMenu=CCMenu:createWithItem(speedupItem)
	speedupMenu:setPosition(ccp(120,60))
	speedupMenu:setTouchPriority(-(self.layerNum-1)*20-4)
	self.contentBg:addChild(speedupMenu)
	if buffLv>=allianceWar2Cfg.buffSkill.b3.maxLv then
	    speedupItem:setEnabled(false)
	end
end


