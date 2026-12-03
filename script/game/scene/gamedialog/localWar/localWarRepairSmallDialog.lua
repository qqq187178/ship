localWarRepairSmallDialog=newSmallDialog:new()

function localWarRepairSmallDialog:new()
	local nc={}
	setmetatable(nc,self)
	self.__index=self

	return nc
end

function localWarRepairSmallDialog:initOtherParams(params)
    if params then
        if params.time then
            self.time = params.time
        end
        if params.callback then
            self.callback = params.callback
        end
    end
end

function localWarRepairSmallDialog:disposeOther()
    base:removeFromNeedRefresh(self)
end

function localWarRepairSmallDialog:initContent()
    local cdTime=self.time-base.serverTime
    if cdTime<0 then
        cdTime=0
    end
    local costGems=cdTime+localWarCfg.reviveCost

    G_addWrapLb(self.contentBg, ccp(15, 220), getlocal("local_war_troops_repair_time"), G_getLS(20,18), self.conW-30, {anchorCcp=ccp(0, 0.5), lbType="center"})
    self.timeLb = G_addWrapLb(self.contentBg, ccp(15, 190), GetTimeStr(cdTime), G_getLS(20,18), self.conW-30, {anchorCcp=ccp(0, 0.5), fColor=G_ColorYellowPro, lbType="center"})
    self.descLb = G_addWrapLb(self.contentBg, ccp(15, 130), getlocal("local_war_troops_repair_desc",{costGems}), G_getLS(20,18), self.conW-30, {anchorCcp=ccp(0, 0.5), lbType="center", fColor=G_ColorOrange})

    --取消
    local function cancleHandler()
         PlayEffect(audioCfg.mouseClick)
         self:close()
    end
    local cancleItem=GetButtonItem("newUI_btn4.png","newUI_btn4.png","newUI_btn4.png",cancleHandler,2,getlocal("cancel"),20)
    local cancleMenu=CCMenu:createWithItem(cancleItem)
    cancleMenu:setPosition(self.conW-120,60)
    cancleMenu:setTouchPriority(-(self.layerNum-1)*20-4)
    self.contentBg:addChild(cancleMenu)
    --确定
    local function sureHandler()
        PlayEffect(audioCfg.mouseClick)

        if self.time then
            local costGems=(self.time-base.serverTime)+localWarCfg.reviveCost
            if(playerVoApi:getGems()<costGems)then
                local needGem=costGems - playerVoApi:getGems()
                GemsNotEnoughDialog(nil,nil,needGem,self.layerNum+1,costGems)
                do return end
            end
            local function reviveCallback()
            	smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("local_war_troops_repair_success"),30)
                if callBack then
			        callBack()
			    end
		        self:close()
            end
            localWarFightVoApi:revive(reviveCallback)
        end
    end
    local leftStr=getlocal("ok")
    local sureItem=GetButtonItem("newUI_btn5.png","newUI_btn5.png","newUI_btn5.png",sureHandler,2,leftStr,20)
    local sureMenu=CCMenu:createWithItem(sureItem)
    sureMenu:setPosition(ccp(120,60))
    sureMenu:setTouchPriority(-(self.layerNum-1)*20-4)
    self.contentBg:addChild(sureMenu)

	base:addNeedRefresh(self)
end

function localWarRepairSmallDialog:tick()
	if self and self.time then
		local cdTime=self.time-base.serverTime
		if cdTime<0 then
			self:close()
		else
			if self.timeLb then
				local timeStr=GetTimeStr(cdTime)
				self.timeLb:setString(timeStr)
			end
			if self.descLb then
				local costGems=cdTime+localWarCfg.reviveCost
			    self.descLb:setString(getlocal("local_war_troops_repair_desc",{costGems}))
			end
		end
	end
end



