-- 战争飞艇 主面板
warAirShipStrengTab1={}

function warAirShipStrengTab1:new(curShipInfo, curPage)
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    nc.layerNum=nil
    nc.airShipSp=nil
    nc.curShipInfo=curShipInfo
	nc.curPage=curPage
	nc.costNode=nil

    G_ap("public/warAirShip/warAirShip_get", 1, true)
    G_ap("public/warAirShip/warAirShip_hx", 1, true)
    G_ap("public/warAirShip/warAirShipIconBig", 1, true)
    return nc
end

function warAirShipStrengTab1:init(parent, layerNum, refreshFun)
	self.parent=parent
    self.layerNum=layerNum
    self.bgLayer=CCLayer:create()
    self.refreshFun=refreshFun
    self:initTableView()
    
    return self.bgLayer
end

function warAirShipStrengTab1:initTableView()
	local bkg1=G_addSp(self.bgLayer, ccp(G_SW*0.5, G_SH-80), "warAirShip_bkg1.jpg", {anchorCcp=ccp(0.5,1)})
    G_addSp(self.bgLayer, ccp(G_SW*0.5, 100), "warAirShip_bkg2.jpg", {anchorCcp=ccp(0.5,0)})

    self:initTop()
    self:initBottom()
end

function warAirShipStrengTab1:initTop()
	local function airShipFun()
        
    end
	
	local function skillFun()
		if self.curShipInfo.cfg.bindSid then
			local function upgeadeCallBackFun()
				self.curShipInfo = warAirShipStrengApi:getInfoById("a"..self.curPage)
			end
        	warAirShipVoApi:showTFLvPanel(self.layerNum, self.curShipInfo, nil, upgeadeCallBackFun)
        end
    end
    local quality=1
	if self.curShipInfo.cfg.bindSid then
		quality=airshipCfg.talent[self.curShipInfo.cfg.bindSid].quality
	end
    self.skillBkg=G_addSp(self.bgLayer, ccp(500, G_SH-420), G_iconBkg_new_tb[quality], {anchorCcp=ccp(0.5,0.5), scale=0.8})
    self.skillIcon=G_addSp(self.skillBkg, G_getC(self.skillBkg), self.curShipInfo.skillIcon or "blueBg.png", {anchorCcp=ccp(0.5,0.5), childNum=2, layerNum=self.layerNum, touchNum=3, callFun=skillFun})
    -- self.skillIcon:setScale(60/G_getW(self.skillBkg))
    if self.curShipInfo.cfg.bindSid==nil then
		self.skillBkg:setAnchorPoint(ccp(9,0.5))
	end

	local function showInfo()
        require "luascript/script/game/scene/gamedialog/warAirShip/warAirShipTab3ListPanel"
        local td = warAirShipTab3ListPanel:new()
        local params = {layerNum = self.layerNum+1, titleStr = getlocal("warAirShip_wqtj"), width = 540, height = 600, notTouch=true}
        td:init(params)
    end
    G_addSp(self.bgLayer, ccp(G_SW-30, G_SH-200), "ac_common_img1.png", {anchorCcp=ccp(0.5,1), layerNum=self.layerNum, callFun=showInfo, scale=0.8})
end

function warAirShipStrengTab1:refreshPage(curPage)
	curPage=curPage or self.curPage
	if curPage then
		self.curPage=curPage
		self.curShipInfo=warAirShipStrengApi:getInfoById("a"..curPage)
	end
	self.refreshFun()
	if self.airShipSp then
		self.airShipSp:stopAllActions()
		self.airShipSp:removeFromParentAndCleanup(true)
		self.airShipSp=nil
	end
	
    self.airShipSp=G_showAirShip(self.curShipInfo.sid)
    self.airShipSp:setPosition(ccp(320, G_SH-380))
    self.bgLayer:addChild(self.airShipSp, 2)

	self.airShipSp:setScale(0.6)

	local buffValue=warAirShipVoApi:getNzBuffByAirshipId(self.curShipInfo.sid)
	local showValue = G_keepNumber(buffValue, 4) * 100
	local showStr = getlocal("buff_name_"..self.curShipInfo.cfg.buffType, {showValue})
	self.buffLb:setString(showStr)
	-- self.buffTipsLb:setString(getlocal("warAirShip_streng_qh_tips",{warAirShipStrengApi:getJC()}))
	
	if self.bkgSp then
		self.bkgSp:removeFromParentAndCleanup(true)
		self.bkgSp=nil
	end

	if self.curShipInfo.cfg.bindSid==nil then
		self.skillBkg:setAnchorPoint(ccp(9,0.5))
	else
		self.skillIcon:initWithSpriteFrameName(self.curShipInfo.skillIcon)
		local quality=airshipCfg.talent[self.curShipInfo.cfg.bindSid].quality
		self.skillBkg:initWithSpriteFrameName(G_iconBkg_new_tb[quality])
		self.skillBkg:setAnchorPoint(ccp(0.5,0.5))
	end
	if self.addBkg then
		self.addBkg:removeFromParentAndCleanup(true)
		self.addBkg=nil
	end

	if self.curShipInfo.quality>=self.curShipInfo.cfg.maxQuality then
		self.addBkg=G_addSp(self.bgLayer, ccp(G_SW*0.5, 82), "warAirShip_bkg2.jpg", {anchorCcp=ccp(0.5,0)})
		self.bkgSp=G_addScale9Sp(self.bgLayer, ccp(0, 100), "BlackAlphaBg.png", CCRect(9, 9, 2, 2), CCSizeMake(G_SW, 362), {anchorCcp=ccp(0,0), childNum=20, opacity=200, layerNum=self.layerNum, touchNum=10, callFun=function()end} )
        G_addWrapLb(self.bkgSp, ccp(10, 80), getlocal("warAirShip_streng_max_level"), G_getLS(25,20), 620,{anchorCcp=ccp(0,0),lbType="center",fColor=G_ColorRed})
        G_addWrapLb(self.bkgSp, ccp(10, 220), self.curShipInfo.gzDesc, G_getLS(22,18), 600,{anchorCcp=ccp(0,0),lbType="center"})

		if self.costNode and tolua.cast(self.costNode,"CCNode") then
			self.costNode:removeFromParentAndCleanup(true)
			self.costNode = nil
		end

        do return end
    end
    
    self.gzLb:setString(self.curShipInfo.gzDesc)

	local item=self.curShipInfo.gzNeedItem
	local hasNum=warAirShipVoApi:getNumByPid(item.key)
	local lbColor=(hasNum>=item.num and G_ColorEquipGreen or G_ColorRed)

	-- 改造飞艇消耗道具显示
	self:refreshCostNode(item, hasNum, item.num, lbColor)

	if self.bkgSp then
        self.bkgSp:removeFromParentAndCleanup(true)
        self.bkgSp=nil
    end
    if self.gzBkg then
		self.gzBkg:removeAllChildrenWithCleanup(true)
		-- 只是清空内容，不删除容器
	end
	
    if warAirShipVoApi:getInfoByShipId(self.curShipInfo.sid).noHas then
    	self.addBkg=G_addSp(self.bgLayer, ccp(G_SW*0.5, 82), "warAirShip_bkg2.jpg", {anchorCcp=ccp(0.5,0)})
        self.bkgSp=G_addScale9Sp(self.bgLayer, ccp(0, 100), "BlackAlphaBg.png", CCRect(9, 9, 2, 2), CCSizeMake(G_SW, 366), {anchorCcp=ccp(0,0), childNum=20, layerNum=self.layerNum, touchNum=10, callFun=function()end} )
        G_addWrapLb(self.bkgSp, ccp(10, 180), getlocal("warAirShip_streng_hx_noHas"), G_getLS(25,20), 620,{anchorCcp=ccp(0,0),lbType="center",fColor=G_ColorRed})

        local function hcFun()
            local function initDataFun(fn,data)
                local ret,sData = base:checkServerData(data)
                if ret==true and G_checkCanRrefreshAfterRequest(self) == true then
                    warAirShipVoApi:initData(sData.data.userairship)
                    self:refreshPage(self.curPage)
                    -- smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("warAirShip_store_hc_success"),30)
                    warAirShipVoApi:showHCSuccessDialog(self.curShipInfo.sid)
                end
            end
            socketHelper:airship_coma(self.curShipInfo.sid, initDataFun)
        end
        local function gotoFun()
        	self.refreshFun(true)
            warAirShipVoApi:showGetDialog(self.layerNum)
        end

        local item=warAirShipStrengApi:getItemByPid(self.curShipInfo.cfg.composeFid)
        local needNum=airshipCfg.fragmentList[self.curShipInfo.cfg.composeFid].needNums
        local fColor=G_ColorEquipGreen
        if item.num>=needNum then
            G_addBtn(self.bkgSp, self.layerNum, ccp(G_SW*0.5,25), getlocal("heroMiniSter_lb38"), "newUI_btn1.png","newUI_btn1.png", hcFun, {anchorCcp=ccp(0.5,0), touchNum=12})
        else
        	fColor=G_ColorRed
            G_addBtn(self.bkgSp, self.layerNum, ccp(G_SW*0.5,25), getlocal("warAirShip_streng_gotoGet"), "newUI_btn1.png","newUI_btn1.png", gotoFun, {anchorCcp=ccp(0.5,0), touchNum=12})
        end

		self:refreshCostNode(item, item.num, needNum, fColor)
    else
       	self:addGzBkg()
    end
end

function warAirShipStrengTab1:initBottom()
	local sy=470
	
	local buffValue=warAirShipVoApi:getNzBuffByAirshipId(self.curShipInfo.sid)
	local showValue = G_keepNumber(buffValue, 4) * 100
	local showStr = getlocal("buff_name_"..self.curShipInfo.cfg.buffType, {showValue})
	

	self.buffLb=G_addWrapLb(self.bgLayer, ccp(20, sy), showStr, G_getLS(22,16), 600,{anchorCcp=ccp(0,0),lbType="center", fColor=G_ColorEquipBlue})
	sy=sy-30
	-- self.buffTipsLb=G_addWrapLb(self.bgLayer, ccp(20, sy), getlocal("warAirShip_streng_qh_tips",{warAirShipStrengApi:getJC()}), G_getLS(22,16), 600,{anchorCcp=ccp(0,0),lbType="center", fColor=ccc3(249,78,65)})
	-- sy=sy-30
	G_addSp(self.bgLayer, ccp(G_SW*0.5, sy), "warAirShip_titleBkg.png", {anchorCcp=ccp(0.5,0.5)})
	G_addLb(self.bgLayer, ccp(G_SW*0.5, sy), getlocal("warAirShip_streng_gzxg"), G_getLS(22,16), {anchorCcp=ccp(0.5,0.5)})
	sy=sy-68
	self.gzLb=G_addWrapLb(self.bgLayer, ccp(20, sy), self.curShipInfo.gzDesc, G_getLS(22,16), 600,{anchorCcp=ccp(0,0),lbType="center"})

	sy=sy-36
	self.gzBkg=G_addScale9Sp(self.bgLayer, ccp(0, sy), "BlackAlphaBg.png", CCRect(9, 9, 2, 2), CCSizeMake(G_SW, 120), {anchorCcp=ccp(0,1)} )
	
	local function gzFun()
		local item=self.curShipInfo.gzNeedItem
		local hasNum=warAirShipVoApi:getNumByPid(item.key)
		if hasNum<item.num then
            smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("warAirShip_streng_gz_noTips"),30)
			do return end
		elseif self.curShipInfo.quality>=self.curShipInfo.cfg.maxQuality then
			do return end
		end
		local function initDataFun(fn,data)
	        local ret,sData = base:checkServerData(data)
	        if ret==true and G_checkCanRrefreshAfterRequest(self) == true then
	            warAirShipVoApi:initData(sData.data.userairship)
	            self:refreshPage()

	            G_addOneEff(self.bgLayer, ccp(G_SW*0.5, G_SH-400), 16, "warAirShip_getEff_a", {childNum = 12, delay = 0.05, isOne = true, scale = 2})

				eventDispatcher:dispatchEvent("airship.refresh.qd")
	        end
	    end
	    socketHelper:airship_update(self.curShipInfo.sid, initDataFun)
	end
	G_addBtn(self.bgLayer, self.layerNum, ccp(G_SW*0.5,120), getlocal("warAirShip_strengBtn_gz"), "newUI_btn1.png", "newUI_btn1.png", gzFun, {anchorCcp=ccp(0.5,0)})

	local item=self.curShipInfo.gzNeedItem
	local hasNum=warAirShipVoApi:getNumByPid(item.key)
	local lbColor=(hasNum>=item.num and G_ColorEquipGreen or G_ColorRed)
	-- 改造飞艇消耗道具显示
	if self.costNode and tolua.cast(self.costNode,"CCNode") then
		self.costNode:removeFromParentAndCleanup(true)
		self.costNode = nil
	end
	if self.curShipInfo.quality < self.curShipInfo.cfg.maxQuality then
		self.costNode = CCNode:create()
		self.costNode:setAnchorPoint(ccp(0.5,0))
		self.bgLayer:addChild(self.costNode, 2)

		self:refreshCostNode(item, hasNum, item.num, lbColor)
	end
end

function warAirShipStrengTab1:addGzBkg()
	local function hxFun(a, b, tag)
		print(tag)
		local tid=self.curShipInfo.gzUnlock[tag]
		warAirShipVoApi:showSkillTrePanel(self, self.layerNum, self.curShipInfo, tid)
	end
	local cfg=self.curShipInfo.gzUnlock
	local iw=100
	local mid=10
	local lx=G_getCenterSx(G_SW, iw, #cfg, mid)
	for k,v in pairs(cfg) do
		local sx=lx+(iw+mid)*(k-1)
		local hxBkg=G_addSp(self.gzBkg, ccp(sx, G_getH(self.gzBkg)*0.5), "warAirShip_hxBkg.png", {anchorCcp=ccp(0.5,0.5), childNum=2, layerNum=self.layerNum, touchNum=2, callFun=hxFun, tag=k})
		local pic=self.curShipInfo.techTreeCfg[v].icon
		G_addSp(hxBkg, ccp(G_getW(hxBkg)*0.5, G_getH(hxBkg)*0.5), pic, {anchorCcp=ccp(0.5,0.5), scale=0.8})
	end
end

function warAirShipStrengTab1:refreshCostNode(item, hasNum, needNum, lbColor)
	if self.costNode and tolua.cast(self.costNode,"CCNode") then
		self.costNode:removeFromParentAndCleanup(true)
		self.costNode = nil
	end
	self.costNode = CCNode:create()
    self.costNode:setAnchorPoint(ccp(0.5,0))
    self.bgLayer:addChild(self.costNode, 21)

	local nodeWidth = 0
	local costIcon, iconScale = G_addItem(self.costNode, self.layerNum, ccp(0, 0), 50, item, {anchorCcp=ccp(0,0.5),isShowNum=false, isHideInfoPanelNum=true, isNoBg=true})
	nodeWidth = nodeWidth + G_getW(costIcon)*iconScale

	local costLb=GetTTFLabel(FormatNumber(hasNum).."/"..FormatNumber(needNum), 20)
	costLb:setAnchorPoint(ccp(0, 0.5))
	costLb:setColor(lbColor)
	self.costNode:addChild(costLb)
	nodeWidth = nodeWidth + G_getW(costLb) + 8

	self.costNode:setContentSize(CCSizeMake(nodeWidth,1))
	costIcon:setPosition(ccp(0,0))
	costLb:setPosition(ccp(G_getW(costIcon)*iconScale+8,0))
	self.costNode:setPosition(ccp(G_SW*0.5-12, 206))

end

function warAirShipStrengTab1:tick()
end

function warAirShipStrengTab1:dispose()
	G_rp("public/warAirShip/warAirShip_get", 1)
	G_rp("public/warAirShip/warAirShip_hx", 1)
    G_rp("public/warAirShip/warAirShipIconBig", 1)
end