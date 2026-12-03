acQdzlReceiveDialog = commonDialog:new()

function acQdzlReceiveDialog:new(callBack,callBack1,parent)
    local nc={
        
    }
    setmetatable(nc, self)

    nc.callBack=callBack
    nc.callBack1=callBack1
    nc.parent=parent

    self.__index=self

    self.bgLayer = nil
    self.layerNum = nil
    G_ap("public/acQdzl/acQdzlImg1")
    acQdzlVoApi:setReceiveDialogFlag(true)
    return nc
end

function acQdzlReceiveDialog:dispose()
    acQdzlVoApi:setReceiveDialogFlag(false)
    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer=nil
    end
    self = nil
    G_rp("public/acQdzl/acQdzlImg1")
    G_rj("public/acQdzl/acQdzl_bg2.jpg")
    G_rj("public/acQdzl/acQdzl_bg4.jpg")
end

function acQdzlReceiveDialog:initTableView()
    self.panelLineBg:setVisible(false)

    self:initTitle()
end

function acQdzlReceiveDialog:initTitle()
    local vo = acQdzlVoApi:getAcVo()
    local cfg = acQdzlVoApi:getCfg()

    local function touchSp()
        self.parent:close()
        self:close()
    end
    local forbidSp = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10, 10, 1, 1),touchSp)
    forbidSp:setContentSize(CCSizeMake(200,80))
    forbidSp:setAnchorPoint(ccp(1, 1))
    forbidSp:setPosition(ccp(G_SW,G_SH))
    forbidSp:setOpacity(0)
    forbidSp:setTouchPriority(-6666)
    self.bgLayer:addChild(forbidSp,3)

    local bg = G_addSp_noPlist(self.bgLayer, "public/acQdzl/acQdzl_bg2.jpg", ccp(G_SW*0.5,G_SH-80), {anchorCcp=ccp(0.5,1),childNum=0})
    local dbg = G_addSp_noPlist(self.bgLayer, "public/acQdzl/acQdzl_bg4.jpg", ccp(G_SW*0.5,G_SH-565), {anchorCcp=ccp(0.5,1),childNum=1})

    local backSprite = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10, 10, 1, 1),function()end)
    backSprite:setContentSize(CCSizeMake(G_SW,40))
    backSprite:setAnchorPoint(ccp(0.5, 0.5))
    backSprite:setPosition(ccp(G_SW / 2,G_SH - 100))
    self.bgLayer:addChild(backSprite,3)

    local timeLabel=GetTTFLabel(getlocal("activity_timeLabel") .. " :"..activityVoApi:getActivityTimeStr(vo.st,vo.et),G_getLS(20,16))
    -- timeLabel:setColor(ccc3(101,227,254))
    timeLabel:setAnchorPoint(ccp(0.5,0.5))
    timeLabel:setPosition(ccp(G_SW / 2,G_SH - 100))
    self.bgLayer:addChild(timeLabel,4)

    local titleBg = G_addSp(self.bgLayer, ccp(G_SW/2, G_SH-150), "acQdzl_titleBg1.png", {anchorCcp=ccp(0.5,0.5),childNum=1})
    G_addLb(titleBg, getCenterPoint(titleBg), getlocal("acQdzl_receive_lb1",{}), G_getLS(20,16), {anchorCcp=ccp(0.5,0.5), childNum=1})

    local titleBg1 = G_addSp(dbg, ccp(G_getW(dbg)/2, G_getH(dbg)-40), "acQdzl_titleBg2.png", {anchorCcp=ccp(0.5,0.5),childNum=1})
    G_addLb(titleBg1, getCenterPoint(titleBg1), getlocal("acQdzl_receive_lb2",{}), G_getLS(20,16), {anchorCcp=ccp(0.5,0.5), childNum=1})

    self.titleBg1 = titleBg1
    self.selIdx = 0
    self:refresh()
end

function acQdzlReceiveDialog:refresh()
	if self ~= nil and self.rNode ~= nil then
		self.rNode:removeFromParentAndCleanup(true)
		self.rNode = nil
	end

	self.rNode = CCNode:create()
	self.rNode:setPosition(0,0)
	self.bgLayer:addChild(self.rNode,7)

    local vo = acQdzlVoApi:getAcVo()
    local cfg = acQdzlVoApi:getCfg()

    local boxPosTb = {ccp(120,G_SH-675),ccp(195,G_SH-795),ccp(330,G_SH-905),ccp(460,G_SH-795),ccp(540,G_SH-675)}
    self.boxTb = {}
    self.boxAniTb = {}
    for i = 1, 5, 1 do
        local function getRwd()
            if self.selIdx == 0 then
                self.selIdx = i
                self:selBox(i)
            end
        end
        local boxPic = "acQdzl_box1.png"
        self.boxTb[i] = G_addSp(self.rNode, boxPosTb[i], boxPic, {scale=0.7,touchNum=4,callFun=getRwd,layerNum=self.layerNum,anchorCcp=ccp(0.5,0.5),childNum=2})
        self.boxAniTb[i] = G_addOneEff(self.rNode, ccpAdd(boxPosTb[i],ccp(-20,-8.5)), 9, "acQdzl_Ani3_", {startIdx = 0,isOne = false,delay = 0.1, scale = 0.65, childNum=4,blendInfo={GL_SRC_ALPHA,GL_ONE}, anchorCcp=ccp(0.5,0.5),isblend=true})
    end
end

function acQdzlReceiveDialog:selBox(idx)
    local function callBack(data)
        local vo = acQdzlVoApi:getAcVo()
        local cfg = acQdzlVoApi:getCfg()
        local rewardPool = FormatItem(cfg["sp"..vo.rType])
        local chooseItem = FormatItem(data.reward)[1]

        if data.reward and data.reward.sft then
            local num = 0
            local data = FormatItem(data.reward)
            if SizeOfTable(data) > 1 then       --只能这样临时处理，大于1的视为自动转化的碎片
                for k, v in pairs(data) do
                    num = num + v.num
                end
                for k, v in pairs(rewardPool) do
                    if v.type == "shipFormation" and v.key == "p6" and v.num == num then
                        chooseItem = G_clone(v)
                    end
                end
            end
        end
        for i = 1, 5, 1 do
            self.boxAniTb[i]:setVisible(false)
            if i == idx then
                local function callFunc()
                    if self ~= nil and self.titleBg1 ~= nil then
                        self.titleBg1:removeFromParentAndCleanup(true)
                        self.titleBg1 = nil
                    end
                    self.boxTb[i]:initWithSpriteFrameName("acQdzl_box2.png")
                    G_addOneEff(self.rNode, ccpAdd(ccp(355,G_SH-780),ccp(-20,-8.5)), 9, "acQdzl_Ani4_", {startIdx = 0,isOne = false,delay = 0.1, scale = 0.95, childNum=4,blendInfo={GL_SRC_ALPHA,GL_ONE}, anchorCcp=ccp(0.5,0.5),isblend=true})
                    if self.callBack1 then
                        self.callBack1()
                    end
                    if self.callBack then
                        self.callBack()
                    end
                    G_addLb(self.rNode, ccp(G_SW/2,100), getlocal("achievement_lb9",{}), G_getLS(20,16), {anchorCcp=ccp(0.5,0.5), childNum=1})

                    local function touchSp()
                        self:close()
                    end
                    local forbidSp = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10, 10, 1, 1),touchSp)
                    forbidSp:setContentSize(CCSizeMake(G_SW,G_SH))
                    forbidSp:setAnchorPoint(ccp(0, 0))
                    forbidSp:setPosition(ccp(0,0))
                    forbidSp:setOpacity(0)
                    forbidSp:setTouchPriority(-8888)
                    self.rNode:addChild(forbidSp,3)

                    G_addItem(self.rNode, self.layerNum, ccp(G_SW/2,G_SH-470), 100, chooseItem, {anchorCcp=ccp(0.5,0.5),childNum=7, isShowNum=true, numSize=20})
                    -- local itemBgPic = G_addSp(self.rNode, ccp(G_SW/2,G_SH-470), chooseItem.iconbg, {scale=1,anchorCcp=ccp(0.5,0.5),childNum=7})
                    -- local itemPic = G_addSp(itemBgPic, getCenterPoint(itemBgPic), chooseItem.pic, {scale=1,anchorCcp=ccp(0.5,0.5),childNum=2})
                    G_addLb(self.rNode, ccp(G_SW/2,G_SH-540), chooseItem.name, G_getLS(20,16), {anchorCcp=ccp(0.5,0.5), childNum=1})

                    G_addOneEff(self.rNode, ccp(G_SW/2,G_SH-470), 7, "acQdzl_Ani8_", {startIdx = 0,isOne = true,delay = 0.1, scale = 0.9, childNum=8,blendInfo={GL_SRC_ALPHA,GL_ONE}, anchorCcp=ccp(0.5,0.5),isblend=true})
                    G_addOneEff(self.rNode, ccp(G_SW/2,G_SH-470), 9, "acQdzl_Ani7_", {startIdx = 0,isOne = false,delay = 0.1, scale = 0.9, childNum=6,blendInfo={GL_SRC_ALPHA,GL_ONE}, anchorCcp=ccp(0.5,0.5),isblend=true})

                end
                local spwanp1 = CCSpawn:createWithTwoActions(CCScaleTo:create(0.6, 1),CCMoveTo:create(0.6, ccp(355,G_SH-780)))
                local cccallFunc = CCCallFunc:create(callFunc)
    
                local acArrp = CCArray:create()
                acArrp:addObject(CCDelayTime:create(0.5))
                acArrp:addObject(spwanp1)
                acArrp:addObject(cccallFunc)
                self.boxTb[i]:runAction(CCSequence:create(acArrp))
            else
                self.boxTb[i]:initWithSpriteFrameName("acQdzl_box2.png")
                self.boxTb[i]:runAction(CCFadeTo:create(0.6,0))
                local boxItem
                for k, v in pairs(rewardPool) do
                    if v.type ~= chooseItem.type or v.key ~= chooseItem.key then
                        boxItem = v
                        table.remove(rewardPool, k)
                        break
                    end
                end

                if boxItem then
                    local itemBgPic = G_addSp(self.boxTb[i], ccp(G_getW(self.boxTb[i])/2-30,130), boxItem.iconbg, {scale=1,anchorCcp=ccp(0.5,0.5),childNum=2})
                    itemBgPic:runAction(CCSpawn:createWithTwoActions(CCFadeTo:create(0.6,0),CCMoveBy:create(0.6,ccp(0,50))))
                    local itemPic = G_addSp(itemBgPic, getCenterPoint(itemBgPic), boxItem.pic, {scale=1,anchorCcp=ccp(0.5,0.5),childNum=2})
                    itemPic:runAction(CCFadeTo:create(0.6,0))
                end
            end
        end
    end
    

    acQdzlVoApi:receive(callBack)
end

function acQdzlReceiveDialog:tick()
    
end