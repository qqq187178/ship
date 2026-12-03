--推荐加入军团小弹板  add by wangdongqi [2021/08/12]
recommendAllianceSmallDialog=smallDialog:new()

function recommendAllianceSmallDialog:new()
	local nc={}
	setmetatable(nc,self)
    G_ap("public/joinAllianceFirst/joinAllianceFirst")
	self.__index=self
	nc.dialogLayer = nil
    nc.sData = {}
	return nc
end

function recommendAllianceSmallDialog:init(layerNum)
    self.layerNum = layerNum

	local function nilFunc()
	end
	local dialogBg = LuaCCSprite:createWithSpriteFrameName("recom_alliance_bg.png",nilFunc)
    local bkgW=dialogBg:getContentSize().width
    local bkgH=dialogBg:getContentSize().height

	self.bgLayer = dialogBg
	self:show()

	self.dialogLayer = CCLayer:create()
	self.dialogLayer:addChild(self.bgLayer,2)
    self.bgLayer:setPosition(ccp(G_VisibleSizeWidth/2 - self.bgLayer:getContentSize().width/2,-G_VisibleSizeHeight/2 + 140 + 115))
	self.dialogLayer:setTouchPriority(-(layerNum-1)*20-1)
	self.dialogLayer:setBSwallowsTouches(true)
	self.bgLayer:setTouchPriority(-(layerNum-1)*20-2)

	local function close()
		--PlayEffect(audioCfg.mouseClick)
		--return self:close()
	end
	sceneGame:addChild(self.dialogLayer,layerNum)
	self.dialogLayer:setPosition(getCenterPoint(sceneGame))

    local touchDialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10, 10, 1, 1), close)
	touchDialogBg:setTouchPriority(-(layerNum-1)*20-1)
	local rect = CCSizeMake(G_VisibleSizeWidth,G_VisibleSizeHeight)
	touchDialogBg:setContentSize(rect)
    touchDialogBg:setOpacity(180)
	touchDialogBg:setPosition(ccp(0,0))
	self.dialogLayer:addChild(touchDialogBg,1)

    --描述部分
    local desLbBg = LuaCCScale9Sprite:createWithSpriteFrameName("recom_alliance_desBg.png", CCRect(40, 15, 2, 1),function()end)
    desLbBg:setPosition(ccp(380, 110))
    desLbBg:setContentSize(CCSize(480, 94))
    dialogBg:addChild(desLbBg)
    local desStr = "first_join_all_des"
    if base.joinReward ~= 1 then
        desStr = "first_join_all_des_1"
    end
    G_addWrapLb(desLbBg, ccp(10, desLbBg:getContentSize().height - 10), getlocal(desStr), G_getLS(18,16), desLbBg:getContentSize().width - 20, {anchorCcp=ccp(0, 1), lbType="left", fColor = ccc3(168, 236, 249)})

    --军团数据部分
    local nameLbBg = G_addSp(dialogBg, ccp(140, 180), "recom_alliance_nameBg.png", {anchorCcp=ccp(0, 0.5)})
    if self.sData ~= nil and self.sData.aname ~= nil then 
        local nameLb = G_addWrapLb(nameLbBg, ccp(10, nameLbBg:getContentSize().height/2),  getlocal("first_join_all_allName", {self.sData.aname}), G_getLS(18,16), 160, {anchorCcp=ccp(0, 0.5), lbType="left"})
    end
    local numstr = "0/0"
    if self.sData ~= nil and self.sData.num ~=nil and self.sData.maxnum ~= nil then
        numstr = self.sData.num.."/"..self.sData.maxnum 
    end 
    local numLabel = G_addWrapLb(nameLbBg, ccp(180, nameLbBg:getContentSize().height/2), getlocal("first_join_all_allMember", {numstr}), G_getLS(18,16), 0, {anchorCcp=ccp(0, 0.5), lbType="left"})
    -- 头像
    if self.sData ~= nil and self.sData.pic ~= nil and self.sData.picBox ~= nil and self.sData.picAdd ~= nil and self.sData.uid ~= nil then
        local pic = self.sData.pic
        local picBox
        if self.sData.picBox or self.sData.picAdd then
            picBox = {self.sData.picBox, self.sData.picAdd }
        end

        local photoBg = playerVoApi:getPlayerPhotoSpGroup(pic,picBox,"player_bgSmall.png",nil,self.sData.uid)
        photoBg:setScale(2)
        photoBg:setAnchorPoint(ccp(0.5, 0.5))
        photoBg:setPosition(70,140)
        dialogBg:addChild(photoBg) 
    end
    --团长名字
    if self.sData ~= nil and self.sData.pname ~= nil then
        G_addWrapLb(dialogBg, ccp(70, 30), self.sData.pname, G_getLS(18,16), 115, {anchorCcp=ccp(0.5, 0.5), lbType="center"})
    end
    --vip
    if self.sData ~= nil and self.sData.vip ~= nil then 
        local vipPngName = "Vip"..self.sData.vip..".png"
        G_addSp(dialogBg, ccp(70, 60), vipPngName, {anchorCcp=ccp(0.5, 0.5)})
    end
    --下边两个按钮
     --残忍拒绝
    local function refusefun()
        local function refuseCallback(fn,data)
            local ret,sData = base:checkServerData(data)
            if ret==true then
                allianceVoApi:setIsOpen()
                local uid = playerVoApi:getUid()
                local key1 = "allianceRecommon".."@"..uid
	            local key2 = "allianceRefuse".."@"..uid
                CCUserDefault:sharedUserDefault():setStringForKey(key1, base.serverTime)
	            local refuseTimes = CCUserDefault:sharedUserDefault():getStringForKey(key2)
                if refuseTimes == "" or refuseTimes == nil then
                    CCUserDefault:sharedUserDefault():setStringForKey(key2, 1)
                else
                    CCUserDefault:sharedUserDefault():setStringForKey(key2, refuseTimes + 1)
                end
                allianceVoApi:setRecommonTimes()
                PlayEffect(audioCfg.mouseClick)
                return self:close()
            end       
        end
        socketHelper:alliance_refuse(refuseCallback, self.sData.aid)
    end
    local refuseBtn = G_addBtn(dialogBg, self.layerNum, ccp(290, 35), getlocal("first_join_all_refuse"), "recom_alliance_btn_bn.png", "recom_alliance_btn_bl.png", refusefun, {anchorCcp=ccp(0.5,0.5),childNum=2, touchNum = 4})
    refuseBtn:setScale(0.8)
     
    --一键加入
    local function joinfun()
        local function applyCallback(fn,data)
            local ret,sData = base:checkServerData(data)
            if ret==true then
                allianceVoApi:setIsOpen()
                PlayEffect(audioCfg.mouseClick)
                return self:close()
            end       
        end
        socketHelper:allianceJoin(0, 1,applyCallback)
    end
    local joinBtn = G_addBtn(dialogBg, self.layerNum, ccp(490, 35), getlocal("first_join_all_quick_join"), "recom_alliance_btn_yn.png", "recom_alliance_btn_yl.png", joinfun, {anchorCcp=ccp(0.5,0.5),childNum=2, touchNum = 4})
    joinBtn:setScale(0.8)

	return self.dialogLayer
end


function recommendAllianceSmallDialog:updateSdata(data)
    if data and data.allianceInfo and next(data.allianceInfo) ~= nil then
        if data.allianceInfo.aInfo.num then
            self.sData.num = data.allianceInfo.aInfo.num
        end
    
        if data.allianceInfo.aInfo.maxnum then
            self.sData.maxnum = data.allianceInfo.aInfo.maxnum
        end
    
        if data.allianceInfo.aInfo.aid then
            self.sData.aid = data.allianceInfo.aInfo.aid
        end
    
        if data.allianceInfo.aInfo.name then
            self.sData.aname = data.allianceInfo.aInfo.name
        end
    
        if data.allianceInfo.oInfo.pic then
            self.sData.pic = data.allianceInfo.oInfo.pic
        end
    
        if data.allianceInfo.oInfo.vip then
            self.sData.vip = data.allianceInfo.oInfo.vip
        end
    
        if data.allianceInfo.oInfo.name then
            self.sData.pname = data.allianceInfo.oInfo.name
        end
    
        if data.allianceInfo.oInfo.picBox then
            self.sData.picBox = data.allianceInfo.oInfo.picBox
        end
    
        if data.allianceInfo.oInfo.picAdd then
            self.sData.picAdd = data.allianceInfo.oInfo.picAdd
        end
    
        if data.allianceInfo.oInfo.uid then
            self.sData.uid = data.allianceInfo.oInfo.uid
        end
    end

end

function recommendAllianceSmallDialog:checkIsOpen()
	if base.allShowedCommonDialog == 0 or base.allShowedSmallDialog == 0 then
		return true
	end
	return false
end


function recommendAllianceSmallDialog:dispose()
    if self.dialogLayer ~= nil and tolua.cast(self.dialogLayer,"CCLayer") then
		self.dialogLayer:removeFromParentAndCleanup(true)
		self.dialogLayer=nil
	end
    self.sData = nil
	self = nil
	G_rp("public/joinAllianceFirst/joinAllianceFirst")
end
