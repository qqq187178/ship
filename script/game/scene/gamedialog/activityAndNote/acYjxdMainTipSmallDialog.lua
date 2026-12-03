--主题展示弹板  add by wangdongqi [2021/08/12]
acYjxdMainTipSmallDialog=smallDialog:new()

function acYjxdMainTipSmallDialog:new()
	local nc={}
	setmetatable(nc,self)
	self.__index=self
	nc.dialogLayer = nil
	return nc
end

function acYjxdMainTipSmallDialog:init(layerNum)
    self.layerNum = layerNum
	local vo = acYjxdVoApi:getAcVo()
    local cfg = vo.acCfg

	self:show()
    local function close()
		PlayEffect(audioCfg.mouseClick)
		return self:close()
	end
	self.dialogLayer = CCLayer:create()


    local touchDialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png", CCRect(10, 10, 1, 1), function()end);
    touchDialogBg:setTouchPriority(-(layerNum - 1) * 20 - 2)
    local rect = CCSizeMake(640, G_VisibleSizeHeight)
    touchDialogBg:setContentSize(rect)
    touchDialogBg:setOpacity(210)
    touchDialogBg:setPosition(getCenterPoint(self.dialogLayer))
    self.dialogLayer:addChild(touchDialogBg, 1);
	self.dialogLayer:setTouchPriority(-(layerNum-1)*20-1)
	self.dialogLayer:setBSwallowsTouches(true)
	-- 主题背景板
	local bkg = G_addSp_noPlist(self.dialogLayer, "public/acYjxd/ac_yjxd_main_tips_bg.jpg", ccp(G_VisibleSizeWidth*0.5,G_VisibleSizeHeight*0.5), {anchorCcp=ccp(0.5,0.5), childNum=2})
	--标题
	local titlestr = "ac_yjxd_main_title_"..vo.themeId
	G_addWrapLb(bkg, ccp(bkg:getContentSize().width/2, bkg:getContentSize().height  - 20), getlocal(titlestr), G_getLS(26,22), 280, {anchorCcp=ccp(0.5, 0.5), lbType="center"})
	local mainsp = "ac_yjxd_main"..vo.themeId..".png"
	G_addSp(bkg, ccp(bkg:getContentSize().width/2,  bkg:getContentSize().height/2), mainsp, {anchorCcp=ccp(0.5, 0.5), scale = 0.8})
	--主题描述
	local shipname
	if acYjxdVoApi:getNowThemId() ==  1 then
		shipname = getlocal("tanke")
	elseif acYjxdVoApi:getNowThemId() ==  2 then
		shipname = getlocal("jianjiche")
	elseif acYjxdVoApi:getNowThemId() ==  3 then
		shipname = getlocal("zixinghuopao")
	elseif acYjxdVoApi:getNowThemId() ==  4 then
		shipname = getlocal("huojianche")
	end
	local desstr =getlocal("ac_yjxd_main_des",{shipname})
	G_addWrapLb(bkg, ccp(bkg:getContentSize().width/2, 90), getlocal(desstr), G_getLS(20,18), 500, {anchorCcp=ccp(0.5, 1), lbType="center", fColor = ccc3(227, 139 ,105)})

 	G_addBtn(self.dialogLayer, self.layerNum, ccp(G_VisibleSizeWidth/2,G_VisibleSizeHeight/ 2 - 250), getlocal("ac_yjxd_btn_continue"), "ac_yjxd_btn_yn.png", "ac_yjxd_btn_yn.png", close, {anchorCcp=ccp(0.5,0.5),  touchNum = 2})
    sceneGame:addChild(self.dialogLayer,layerNum)
	self.dialogLayer:setPosition(ccp(0, 0))

    return self.dialogLayer
end

function acYjxdMainTipSmallDialog:dispose()

    if self.dialogLayer ~= nil  and tolua.cast(self.dialogLayer,"CCLayer") then
		self.dialogLayer:removeFromParentAndCleanup(true)
		self.dialogLayer=nil
	end
	self = nil
end
