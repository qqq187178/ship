-- 活动天外来敌 奖励预览
acTwldRewardShowSD=newSmallDialog:new()

function acTwldRewardShowSD:new()
	local nc={}
	setmetatable(nc,self)
	self.__index=self

	return nc
end

function acTwldRewardShowSD:disposeOther()

end

function acTwldRewardShowSD:initContent()

    local function addRwdCell(idx, posY)
		local rwdBgSp = G_addScale9Sp(self.bgLayer, ccp(self.dialogWidth/2, posY), "newUI_bkg6.png", CCRect(9, 9, 2, 2), CCSizeMake(520, 195), {anchorCcp=ccp(0.5, 1)})

		local titleBgSp = G_addSp(rwdBgSp, ccp(G_getW(rwdBgSp)/2, G_getH(rwdBgSp)), "newUI_titleBkg3.png", {noTouch=true, anchorCcp=ccp(0.5,1), childNum=1})

		G_addWrapLb(titleBgSp, ccp(G_getW(titleBgSp)/2, G_getH(titleBgSp)/2), getlocal("ac_twld_rwdTitle" .. idx), G_getLS(20,16), G_getW(titleBgSp), {anchorCcp=ccp(0.5,0.5), childNum=1, lbType="center", lbTypeV="center"})

		G_addWrapLb(rwdBgSp, ccp(G_getW(rwdBgSp)/2, G_getH(rwdBgSp)-55), getlocal("ac_yxzhq_rDesc1"), G_getLS(20,16), G_getW(titleBgSp), {anchorCcp=ccp(0.5,0.5), childNum=1, lbType="center", lbTypeV="center", fColor=G_weakWarningColor})
		
		local rwdTb = FormatItem(acTwldVoApi:getCfg("p"..idx), nil, true)
    	if #rwdTb > 0 then
        	G_addRewardListTableView(rwdBgSp,CCSizeMake(G_getW(rwdBgSp)-20,100),ccp(10,10),self.layerNum,rwdTb,{isShowFDJ=true,isShowNum=true, cellWidth=90, itemSpace=15})
		end
	end

	addRwdCell(1, self.dialogHeight-55)
	addRwdCell(2, self.dialogHeight-260)

	local upforbidBg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10, 10, 1, 1),function()end)
	upforbidBg:setTouchPriority(- (self.layerNum - 1 ) * 20 - 6)
	upforbidBg:setContentSize(CCSizeMake(200, self.dialogHeight))
	-- upforbidBg:setOpacity(0)
	upforbidBg:setAnchorPoint(ccp(1,0))
	upforbidBg:setPosition(ccp(0,0))
	self.bgLayer:addChild(upforbidBg,1)

	local downforbidBg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10, 10, 1, 1),function()end)
	downforbidBg:setTouchPriority(- (self.layerNum - 1 ) * 20 - 6)
	downforbidBg:setContentSize(CCSizeMake(200, self.dialogHeight))
	-- downforbidBg:setOpacity(0)
	downforbidBg:setAnchorPoint(ccp(0,0))
	downforbidBg:setPosition(ccp(self.dialogWidth,0))
	self.bgLayer:addChild(downforbidBg,1)
end
