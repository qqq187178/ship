--首次加入军团领奖前小弹板  add by wangdongqi [2021/08/12]
joinAllianceFirstSmallDialog=smallDialog:new()

function joinAllianceFirstSmallDialog:new()
	local nc={}
	setmetatable(nc,self)
    G_ap("public/joinAllianceFirst/joinAllianceFirst")
	self.__index=self
	nc.dialogLayer = nil
	return nc
end

function joinAllianceFirstSmallDialog:init(layerNum)
    self.layerNum = layerNum

	local function nilFunc()
	end
	local dialogBg = LuaCCSprite:createWithSpriteFrameName("joinalliance_first_bg.png",nilFunc)
    local bkgW=dialogBg:getContentSize().width
    local bkgH=dialogBg:getContentSize().height

	self.bgLayer = dialogBg
	self:show()

	self.dialogLayer = CCLayer:create()
	self.dialogLayer:addChild(self.bgLayer,2)
    self.bgLayer:setPosition(ccp(G_VisibleSizeWidth/2 - self.bgLayer:getContentSize().width/2,G_VisibleSizeHeight/2 - self.bgLayer:getContentSize().height/2 - 100))
	self.dialogLayer:setTouchPriority(-(layerNum-1)*20-1)
	self.dialogLayer:setBSwallowsTouches(true)
	self.bgLayer:setTouchPriority(-(layerNum-1)*20-2)

	local function close()
		PlayEffect(audioCfg.mouseClick)
		return self:close()
	end
	local touchDialogBg = G_addSp_noPlist(self.dialogLayer, "public/joinAllianceFirst/joinalliance_first_Mbg.jpg", ccp(0,0), {anchorCcp=ccp(0.5,0.5), childNum=1,layerNum = self.layerNum,touchNum = 1,callFun=close,scale=1.5})
	sceneGame:addChild(self.dialogLayer,layerNum)
	self.dialogLayer:setPosition(getCenterPoint(sceneGame))

    --关闭按钮
	local btn = G_addBtn(dialogBg, self.layerNum, ccp(550, 570), "", "first_join_all_close.png","first_join_all_close.png", close, {anchorCcp=ccp(0.5,0.5), childNum=2, touchNum = 4})
    --背景光
    local lightBg = G_addSp(self.dialogLayer, ccp(0, 50), "joinalliance_first_light_bg.png", {anchorCcp=ccp(0.5, 0.5)})
    lightBg:setScale(640/ lightBg:getContentSize().width)
    --火光
    local fireSp = G_addSp(self.dialogLayer, ccp(0, 130), "joinalliance_first_fire.png", {anchorCcp=ccp(0.5, 0.5)})
    fireSp:setScale(2)
    --标题文本
    local firstLb = G_addWrapLb(dialogBg, ccp(120, 280), getlocal("first_join_all_title1"), G_getLS(50,30), 130, {anchorCcp=ccp(0, 0.5), lbType="left"})
    firstLb:setColor(ccc3(247, 239, 192))
    --首次后边的加入军团
    local joinLb = G_addWrapLb(dialogBg, ccp(220, 280), getlocal("first_join_all_title2"), G_getLS(36,26), dialogBg:getContentSize().width/2 - firstLb:getContentSize().width , {anchorCcp=ccp(0, 0.5), lbType="left"})
    joinLb:setColor(ccc3(247, 239, 192))
    joinLb:setPositionX(firstLb:getPositionX() + firstLb:getContentSize().width + 5)

    --下面的四个背景四个星星 四个文本
    local bgSp1 = G_addSp(dialogBg, ccp(120, 210), "joinalliance_first_lb_bg.png", {anchorCcp=ccp(0, 0.5)})
    local bgSp2 = G_addSp(dialogBg, ccp(120, 150), "joinalliance_first_lb_bg.png", {anchorCcp=ccp(0, 0.5)})
    local bgSp3 = G_addSp(dialogBg, ccp(330, 210), "joinalliance_first_lb_bg.png", {anchorCcp=ccp(0, 0.5)})
    local bgSp4 = G_addSp(dialogBg, ccp(330, 150), "joinalliance_first_lb_bg.png", {anchorCcp=ccp(0, 0.5)})
    local star1 = G_addSp(bgSp1, ccp(17, 40), "joinallaince_first_star.png", {anchorCcp=ccp(0.5, 0.5)})
    local star2 = G_addSp(bgSp2, ccp(17, 40), "joinallaince_first_star.png", {anchorCcp=ccp(0.5, 0.5)})
    local star3 = G_addSp(bgSp3, ccp(17, 40), "joinallaince_first_star.png", {anchorCcp=ccp(0.5, 0.5)})
    local star4 = G_addSp(bgSp4, ccp(17, 40), "joinallaince_first_star.png", {anchorCcp=ccp(0.5, 0.5)})
    G_addWrapLb(bgSp1, ccp(30, 50), getlocal("first_join_all_info1"), G_getLS(18,14), bgSp1:getContentSize().width - 40 , {anchorCcp=ccp(0, 1), lbType="left", fColor = ccc3(255, 255, 185)})
    G_addWrapLb(bgSp2, ccp(30, 50), getlocal("first_join_all_info2"), G_getLS(18,14), bgSp1:getContentSize().width - 40, {anchorCcp=ccp(0, 1), lbType="left", fColor = ccc3(255, 255, 185)})
    G_addWrapLb(bgSp3, ccp(30, 50), getlocal("first_join_all_info3"), G_getLS(18,14), bgSp1:getContentSize().width - 40, {anchorCcp=ccp(0, 1), lbType="left", fColor = ccc3(255, 255, 185)})
    G_addWrapLb(bgSp4, ccp(30, 50), getlocal("first_join_all_info4"), G_getLS(18,14), bgSp1:getContentSize().width - 40, {anchorCcp=ccp(0, 1), lbType="left", fColor = ccc3(255, 255, 185)})

    --获得奖励文本底图
    local rewardLbBg = LuaCCScale9Sprite:createWithSpriteFrameName("joinalliance_first_reward_lbbg.png", CCRect(40, 15, 2, 1),function()end)
    rewardLbBg:setPosition(ccp(dialogBg:getContentSize().width / 2, 100))
    rewardLbBg:setContentSize(CCSize(350, 36))
    dialogBg:addChild(rewardLbBg)

    G_addWrapLb(rewardLbBg, ccp(rewardLbBg:getContentSize().width / 2, 18), getlocal("first_join_all_rewardDes"), G_getLS(20,16), rewardLbBg:getContentSize().width - 70, {anchorCcp=ccp(0.5, 0.5), lbType="center", fColor = ccc3(255, 255, 185)})


    local rewardTab = FormatItem(playerCfg.firstJoinAllianceCfg.reward) or {}
    for i = 1, #rewardTab do
        local icon,iconScale
        icon,iconScale = G_getItemIcon(rewardTab[i],80,true,self.layerNum)
        icon:setTouchPriority(-(self.layerNum-1)*20-3)
        icon:setAnchorPoint(ccp(0.5,0.5))
        icon:setPosition(ccp(200 + 130*(i-1),40))
        dialogBg:addChild(icon)
    end
    --下边两个按钮
    --创建
    local function createfun()
        eventDispatcher:dispatchEvent("open_create_alliance")
		PlayEffect(audioCfg.mouseClick)
		return self:close()
    end
    local createBtn = G_addBtn(dialogBg, self.layerNum, ccp(210, -40), getlocal("first_join_all_create"), "joinalliance_first_btn_ynor.png", "joinalliance_first_btn_ylight.png", createfun, {anchorCcp=ccp(0.5,0.5),childNum=2, touchNum = 4})
    --一键
    local function quickfun()
        local function applyCallback(fn,data)
            local ret,sData = base:checkServerData(data)
            if ret==true then
                PlayEffect(audioCfg.mouseClick)
                return self:close()
            end       
        end
        socketHelper:allianceJoin(0, 1,applyCallback)
    end
    local quickBtn = G_addBtn(dialogBg, self.layerNum, ccp(450, -40), getlocal("first_join_all_quick_join"), "joinalliance_first_btn_bnor.png", "joinalliance_first_btn_blight.png", quickfun, {anchorCcp=ccp(0.5,0.5),childNum=2, touchNum = 4})
	return self.dialogLayer
end

function joinAllianceFirstSmallDialog:dispose()

    if self.dialogLayer ~= nil  and tolua.cast(self.dialogLayer,"CCLayer") then
		self.dialogLayer:removeFromParentAndCleanup(true)
		self.dialogLayer=nil
	end
	self = nil
    G_rj("public/joinAllianceFirst/joinalliance_first_Mbg.jpg")
	G_rp("public/joinAllianceFirst/joinAllianceFirst")
end
