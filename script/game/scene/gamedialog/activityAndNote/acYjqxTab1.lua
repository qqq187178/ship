acYjqxTab1={}

function acYjqxTab1:new()
    local nc = {}
    setmetatable(nc, self)
	self.__index=self
    nc.proItem = {}
    nc.boxNodeArr = {}
    nc.proItem = {}
    nc.effectNodeArr = {}
    nc.isJumpAni = false
    nc.plistTb = {}

    G_ap("public/acTycj/acTycjImage2")
	return nc
end	

function acYjqxTab1:init(layerNum, parent)
    self.bgLayer = CCLayer:create()
    self.layerNum = layerNum
    self.parent = parent

    self.isClick = true
    self.twoFlag = false
    self.drawIndex = 1  
    self.lotteryIndex = -1
    self.reward = {}

    self.vo= acYjqxVoApi:getAcVo()
    
    if self.vo and self.vo.appear and self.vo.appear >= 3 then
        self.aniCfg = {
            {pos = ccp(320,G_SH - 609),rotation = 25.5,delaytime = 0},
            {pos = ccp(410,G_SH - 652),rotation = -22.3,delaytime = 0.4},
            {pos = ccp(500,G_SH - 615),rotation = 120.5,delaytime = 0.6},
            {pos = ccp(408,G_SH - 768),rotation = 180,delaytime = 1},
            {pos = ccp(318,G_SH - 768),rotation = 180,delaytime = 1.2},
            {pos = ccp(228,G_SH - 768),rotation = -120,delaytime = 1.6},
            {pos = ccp(140,G_SH - 615),rotation = 22.8,delaytime = 1.8},
            {pos = ccp(230,G_SH - 652),rotation = -25.1,delaytime = 2},
        }
    else
        self.aniCfg = {
            {pos = ccp(320,G_SH - 625),rotation = -35,delaytime = 0},
            {pos = ccp(420,G_SH - 565),rotation = 35,delaytime = 0.4},
            {pos = ccp(510,G_SH - 630),rotation = 135,delaytime = 0.6},
            {pos = ccp(420,G_SH - 715),rotation = 150,delaytime = 0.8},
            {pos = ccp(320,G_SH - 770),rotation = -150,delaytime = 1},
            {pos = ccp(220,G_SH - 715),rotation = -135,delaytime = 1.2},
            {pos = ccp(130,G_SH - 630),rotation = -35,delaytime = 1.4},
            {pos = ccp(220,G_SH - 565),rotation = 35,delaytime = 1.6},
        }
    end
    self:initView()
    return self.bgLayer
end

function acYjqxTab1:initView()

    local proBg = LuaCCScale9Sprite:createWithSpriteFrameName("ac_yjqx_prof_sc9.png",CCRect(42,20,2,2),function()end)
    proBg:setTouchPriority(-(self.layerNum-1)*20-9)
    local rect=CCSizeMake(84,388)
    proBg:setContentSize(rect)
    proBg:setAnchorPoint(ccp(0,0))
    proBg:setPosition(ccp(G_SW - 90,G_SH - 595))
    self.bgLayer:addChild(proBg,2)
    self.proBg=proBg
    if self.vo and self.vo.appear and self.vo.appear >= 6 then 
        local skinSp, plistTb = tradeWarVoApi:getSkinSpByCfgId(self.vo.acCfg.show)
        skinSp:setAnchorPoint(ccp(0.5,0.5))
        skinSp:setPosition(G_SW/2,G_SH-452)
        if self.vo.appear == 8 or self.vo.appear == 9 or self.vo.appear == 10 or self.vo.appear == 12 or self.vo.appear == 13 or self.vo.appear == 14 then
            skinSp:setPosition(G_SW/2,G_SH-350)
        end
        self.bgLayer:addChild(skinSp,1)
        for k,v in pairs(plistTb) do
            table.insert(self.plistTb, v)
        end
        if self.vo.appear==12 then
            G_addOneEff(skinSp, ccp(280,310-95), 10, "ac_yjqx_eff_v12_", {delay = 0.1, childNum=1,scale=2, isblend=false,blendInfo={GL_SRC_ALPHA,GL_ONE}})
        elseif self.vo.appear==13 then
            G_addOneEff(skinSp, ccp(230,400-305), 10, "ac_yjqx_eff_v13_", {delay = 0.1, childNum=1,scale=1, isblend=false,blendInfo={GL_SRC_ALPHA,GL_ONE}})
        end
    elseif self.vo and self.vo.appear and self.vo.appear >= 3 then
        if self.vo.acCfg and self.vo.acCfg.show then
            local skinSp, plistTb = tradeWarVoApi:getSkinSpByCfgId(self.vo.acCfg.show)
            skinSp:setAnchorPoint(ccp(0.5,0.5))
            skinSp:setPosition(G_SW/2,G_SH-410)
            self.bgLayer:addChild(skinSp,2)
            for k,v in pairs(plistTb) do
                table.insert(self.plistTb, v)
            end

            if self.vo.acCfg.show ~= 15 then
                local baseTime = 0.7
                local baseRotate = 1
                local ccRotate1 = CCRotateBy:create(baseTime, baseRotate)
                local ccMoveBy1=CCMoveBy:create(baseTime,ccp(0,-2))
                local ccSpawn1 = CCSpawn:createWithTwoActions(ccRotate1,ccMoveBy1)

                local ccRotate2 = CCRotateBy:create(baseTime, baseRotate)
                local ccMoveBy2=CCMoveBy:create(baseTime,ccp(0,-2))
                local ccSpawn2 = CCSpawn:createWithTwoActions(ccRotate2,ccMoveBy2)

                local ccRotate3 = CCRotateBy:create(baseTime, -baseRotate)
                local ccMoveBy3=CCMoveBy:create(baseTime,ccp(0,2))
                local ccSpawn3 = CCSpawn:createWithTwoActions(ccRotate3,ccMoveBy3)

                local ccRotate4 = CCRotateBy:create(baseTime, -baseRotate)
                local ccMoveBy4=CCMoveBy:create(baseTime,ccp(0,2))
                local ccSpawn4 = CCSpawn:createWithTwoActions(ccRotate4,ccMoveBy4)

                local acArr1 = CCArray:create()
                acArr1:addObject(ccSpawn1)
                acArr1:addObject(ccSpawn2)
                acArr1:addObject(ccSpawn3)
                acArr1:addObject(ccSpawn4)

                skinSp:runAction(CCRepeatForever:create(CCSequence:create(acArr1)))
            end

            G_addOneEff(self.bgLayer, ccp(G_SW/2,G_SH-410+48), 9, "ac_yjqx_w", {startIdx = 0,isOne = false,delay = 0.1, scale = 1, childNum=1,blendInfo={GL_SRC_ALPHA,GL_ONE}})
        end
    end

    self.hbNumLb = G_addWrapLb(proBg, ccp(50,24), "", G_getLS(18,16), 80, {anchorCcp=ccp(0.5,0.5),lbType = "center",lbTypeV = "top"})

    local proNode = G_addNode(proBg,ccp(41,60),{anchorCcp = ccp(0,0)})
    proNode:setContentSize(CCSizeMake(11,309))

    local costItem = FormatItem(self.vo.acCfg.activeProp,nil,true)[2] 

    local pW,pH = G_getW(proNode),G_getH(proNode)

    local size = SizeOfTable(self.vo.acCfg.reward1)
    self.maxPro = self.vo.acCfg.reward1[size].need

    local proSpr,proSpr2 = AddProgramTimer(proNode,ccp(pW / 2,pH / 2),101,102,nil,"ac_yjqx_spro_f.png","ac_yjqx_spro.png",103)
    self.timerSprite = tolua.cast(proNode:getChildByTag(101),"CCProgressTimer")
    local proBg = tolua.cast(proNode:getChildByTag(103),"CCProgressTimer")
    self.timerSprite:setPercentage(0)
    proSpr:setRotation(-90)
    proBg:setRotation(-90)

    for key, value in pairs(self.vo.acCfg.reward1) do
         --宝箱
        local function jumpFunc(idx)
            -- if G_checkClickEnable()==false then
            --     do return end
            -- else
            --     base.setWaitTime=G_getCurDeviceMillTime()
            -- end
            return self:clickBox(idx)
        end
        local rd = FormatItem(value.r,nil,true)[1]
        -- print("fdsjlfjdslfjdslfds")
        -- G_dayin(rd)
        local y = pH * (key / size) - 20
        local rItem = G_addItem(proNode,self.layerNum+1,ccp(-22,y),40,rd,{isNoBg = true,anchorCcp = ccp(0.5,0.5),callFun = jumpFunc,tag = value.index})
        local cItem = G_addItem(proNode,self.layerNum+1,ccp(30,y + 6),40,costItem,{isNoBg = true,anchorCcp = ccp(0.5,0.5),tag = key})
        local cLb = G_addLb(proNode,ccp(30,y-10),value.need,G_getLS(16,16),{anchorCcp = ccp(0.5,0.5)})
        local rLb = G_addLb(proNode,ccp(-22,y-25),rd.num,G_getLS(16,16),{anchorCcp = ccp(0.5,0.5)})
        local maskPic = "ac_yjqx_mg_mask.png"
        if self.vo and self.vo.appear and self.vo.appear >= 3 then
            maskPic = "ac_yjqx_mg_mask_v"..self.vo.appear..".png"
        end
        local maskSp = G_addSp(proNode, ccp(-22,y), maskPic, {scale = 0.4,anchorCcp=ccp(0.5,0.5)})
        local rEff = G_addOneEff(proNode,ccp(-22,y + 3),10,"ac_yjqx_eff_mgh_",{scale = 1,delay=0.1 ,startIdx=1, blendInfo={GL_SRC_ALPHA,GL_ONE},isOne=false,anchorCcp=ccp(0.5,0.5)})
        rEff:setVisible(false)
        self.boxNodeArr[value.index] = {maskSp = maskSp,rEff = rEff,rItem =rItem,cItem = cItem,cLb = cLb}
    end

    local addH = 0
    if self.vo and self.vo.appear and (self.vo.appear == 6 or self.vo.appear == 14) then
        addH = -30
    elseif self.vo and self.vo.appear and (self.vo.appear == 8 or self.vo.appear == 9 or self.vo.appear == 10 or self.vo.appear == 12 or self.vo.appear == 13 or self.vo.appear == 15) then
        addH = -60
    end
    local item = FormatItem(self.vo.acCfg.activeProp,nil,true)[1] 
    local icon = G_addSp(self.bgLayer, ccp(G_SW / 2 - 15,G_is5x(200+addH,44)+55), item.pic, {scale = 0.5,childNum = 1,anchorCcp=ccp(0.5,0.5)})
    self.proNum = G_addLb(self.bgLayer, ccp(G_SW / 2 + 15,G_getPy(icon)),"", G_getLS(20,16), {anchorCcp=ccp(0,0.5), childNum=1})

    local function drawfunc()
        if G_checkClickEnable()==false then
            do return end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        self:drawBack()
    end
    local btnPic = "ac_yjqx_btn.png"
    local lbColor = ccc3(158,91,132)
    local btnStr = getlocal("ac_yjqx_draw_btn")
    if self.vo and self.vo.appear and self.vo.appear >= 3 then
        btnPic = "newUI_btn8.png"
        lbColor = G_ColorWhite
        btnStr = getlocal("ac_yjqx_draw_btn_v"..self.vo.appear)
    end
    local drawBtn ,menu,btnLb = G_addBtn(self.bgLayer, self.layerNum+1, ccp(G_SW / 2,G_is5x(200+addH,44)),btnStr, btnPic, btnPic, drawfunc, {anchorCcp=ccp(0.5, 0.5),childNum = 10})
    btnLb:setColor(lbColor)
    self.drawBtn = drawBtn
    -- self.rewardEffect = G_addOneEff(self.bgLayer,ccp(0,0),10,"ac_yjqx_eff_reward_",{childNum = 10,delay=0.1 ,startIdx=1, blendInfo={GL_SRC_ALPHA,GL_ONE},isOne=false,anchorCcp=ccp(0.5,0.5)})
    -- self.rewardEffect:setVisible(false)
    self:initProItem()

    --特效层
    self.effectLayer = CCLayer:create()
    self.bgLayer:addChild(self.effectLayer,99)

    --屏蔽层
    local function maskfunc()
        self:clickMaskFunc()
    end
    local maskLayer = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10, 10, 1, 1),maskfunc)
    maskLayer:setTouchPriority(-(self.layerNum)*20-5)
    maskLayer:setContentSize(CCSizeMake(G_SW,G_SH))
    maskLayer:setVisible(false)
    maskLayer:setOpacity(0)
    maskLayer:setPosition(ccp(9999,0))
    maskLayer:setAnchorPoint(ccp(0,0))
    self.bgLayer:addChild(maskLayer,99)
    self.maskLayer = maskLayer
end

function acYjqxTab1:clickMaskFunc()
    print("点击屏蔽层")
    if self.isJumpAni then
        return 
    end
    self.isJumpAni = true

    if tolua.isnull(self.effectLayer) == false then
        self.effectLayer:removeAllChildrenWithCleanup(true)
    end

    self:showRewardEffect()
end

function acYjqxTab1:setMaskLayer(able)
    self.maskLayer:setVisible(able)
    if able then
        self.maskLayer:setPosition(ccp(0,0))
    else
        self.maskLayer:setPosition(ccp(9999,0))
    end
end

function acYjqxTab1:drawBack(idx)
    self.drawIndex = 1  
    self.lotteryIndex = -1
    self.twoFlag = false
    -- self.rewardEffect:setVisible(false)

    local able = acYjqxVoApi:checkLottery()
    if able <= 0 then
        G_showTipsDialog(getlocal("ac_yjqx_draw_tips"))
        do return end
    end

    local item2 = FormatItem(self.vo.acCfg.activeProp,nil,true)[1] 
    local num2 = acYjqxVoApi:getYjqxProNum(item2.key)
    if num2 <= 0 then
        G_showTipsDialog(getlocal("activity_newTech_pNotEnought"))
        do return end
    end

    if self.isClick == false then
        do return end
    end
    self.isClick = false
    self:setMaskLayer(true)

    local function callback(fn,data)
        local ret,sData = base:checkServerData(data)
        if ret == true then
            if sData.data.yjqx then
                if G_checkCanRrefreshAfterRequest(self,{layerType="CCLayer"})== true then
                    acYjqxVoApi:updateData(sData.data.yjqx)
                    self.lotteryIndex = sData.data.yjqx.idx
                    self.reward = sData.data.yjqx.reward
                    self:showDrawAni()
                end
            end
        else
            self.isClick = true
            self:setMaskLayer(false)
        end
    end
    socketHelper:yjqx_lottery(callback)
end

function acYjqxTab1:clickBox(idx)
    local item = FormatItem(self.vo.acCfg.activeProp,nil,true)[2] 
    local cfg = self.vo.acCfg.reward1[idx]
    local vo = acYjqxVoApi:getAcVo()
    local num = vo.pnum or 0
    if num >= cfg.need and self.vo.r1[idx] == 0 then
        local function callback(fn,data)
            local ret,sData = base:checkServerData(data)
            if ret == true then
                if sData.data.yjqx then
                    if G_checkCanRrefreshAfterRequest(self,{layerType="CCLayer"})== true then
                        acYjqxVoApi:updateData(sData.data.yjqx)
                        FormatItem2(sData.data.yjqx.reward, nil, true)
                        self:updateUI()
                        G_dadian2("ac_yjqx_exchange_1_" .. idx)
                        self.parent:refreshRedPoint()
                    end
                end
            end
        end
        socketHelper:yjqx_exchange(1,idx,callback)
        return false
    else
        return true
    end
end

function acYjqxTab1:updateUI()
    local item = FormatItem(self.vo.acCfg.activeProp,nil,true)[2] 
    local num = acYjqxVoApi:getYjqxProNum(item.key)
    num = self.vo.pnum  or 0
    local size = SizeOfTable(self.vo.acCfg.reward1)
    local max = 0 
    local maxNeed = self.vo.acCfg.reward1[size].need
    for key, value in pairs(self.boxNodeArr) do
        local cfg = self.vo.acCfg.reward1[key]
        value.cLb:setString(cfg.need)
        value.rEff:setVisible(num >= cfg.need and self.vo.r1[key] == 0)
        value.maskSp:setVisible(num < cfg.need and self.vo.r1[key] == 0)
        if num >= cfg.need then
            if max < key then
                max = key
            end
        end
    end
    self.timerSprite:setPercentage(max / size * 100)

    for key, value in pairs(self.proItem) do
        local cannum = acYjqxVoApi:getItemCanLotteryNums(key)
        value.mask:setVisible(cannum <= 0)
        value.lbNum:setString(cannum .. "/" ..self.vo.acCfg.getLimit[key])
        if cannum <= 0 then
            value.lbNum:setColor(ccc3(188,60,60))
        end
    end

    local item2 = FormatItem(self.vo.acCfg.activeProp,nil,true)[1] 
    local num2 = acYjqxVoApi:getYjqxProNum(item2.key)
    self.proNum:setString(num2)

    self.hbNumLb:setString(getlocal("ac_yjqx_tab1_pro_num",{self.vo.pnum or 0}))
end

function acYjqxTab1:initProItem()
    local MH = 1136
    local proCfg = {
        {rpos = ccp(320,G_SH - (MH - 508))},
        {rpos = ccp(419,G_SH - (MH - 573))},
        {rpos = ccp(508,G_SH - (MH - 508))},
        {rpos = ccp(419,G_SH - (MH - 420))},
        {rpos = ccp(320,G_SH - (MH - 366))},
        {rpos = ccp(221,G_SH - (MH - 420))},
        {rpos = ccp(132,G_SH - (MH - 508))},
        {rpos = ccp(221,G_SH - (MH - 573))},
    }

    if self.vo and self.vo.appear and self.vo.appear >= 3 then
        local temp = G_addSp_noPlist(self.bgLayer, "public/acYjqx/ac_yjqx_tableBg_v"..self.vo.appear..".png", ccp(G_SW/2,G_SH-700), {anchorCcp=ccp(0.5,0.5), childNum=0})
        if self.vo.appear == 4 then
            temp:setPosition(ccp(G_SW/2,G_SH-670))
        end
    end

    local width = 80
    local rdList = FormatItem(self.vo.acCfg.pool,nil,true)
    for i = 1,#proCfg do
        local rd = rdList[i]
        local pos = proCfg[i].rpos
        if self.vo and self.vo.appear and self.vo.appear >= 3 then
            pos = self.aniCfg[i].pos
        end
        if self.vo and self.vo.appear and self.vo.appear == 10 and self.vo.appear == 12 and self.vo.appear == 13 then
            pos.y = pos.y + 40
        elseif self.vo and self.vo.appear and self.vo.appear == 14 then
            pos.y = pos.y + 75
        end
        local item = G_addItem(self.bgLayer,self.layerNum+1,pos,width,rd,{isShowNum = true,anchorCcp = ccp(0.5,0.5),tag = i})
        local mask = G_addScale9Sp(self.bgLayer,pos, "BlackBg.png", CCRect(2, 2, 2, 2), CCSizeMake(width, width), {anchorCcp=ccp(0.5,0.5),opacity = 100})
        local lbNum = G_addLb(self.bgLayer,ccp(pos.x,pos.y - 40 - 11),"",G_getLS(18,16),{anchorCcp = ccp(0.5,0.5)})
        local getPic = "ac_yjqx_ok_get.png"
        if self.vo and self.vo.appear and self.vo.appear >= 3 then
            getPic = "ac_yjqx_ok_get_v3.png"
        end
        local getSp = G_addSp(mask,ccp(80,80), getPic, {anchorCcp=ccp(1,1)})
        mask:setVisible(false)
        if rd and rd.type == "p" then
            G_showPropDetail2(rd.key,item,nil,nil,self.layerNum + 1,88,0)
        end
        self.proItem[i] = {getSp = getSp,item = item,mask = mask,lbNum = lbNum}
    end
end

function acYjqxTab1:showDrawAni()
    local function drawAniFunc()
        self.drawIndex = self.drawIndex + 1
        if self.drawIndex > 8 then
            self.drawIndex = 1
            if self.lotteryIndex == 1 then 
                self:showRewardEffect()
            end
        end
    end

    local function drawAniFunc2()           --第二轮抽奖回调
        self.drawIndex = self.drawIndex + 1
        if self.drawIndex == self.lotteryIndex then
            self:showRewardEffect()
        end
    end
    local size = SizeOfTable(self.aniCfg)
    for key, value in pairs(self.aniCfg) do
        if self.twoFlag == true then
            if key < self.lotteryIndex then
                local time = key * 0.2 + 2
                local drawAni = G_addOneEff(self.effectLayer,value.pos,8,"acTycj_effect2_1_",{delayTime1 = time,callBack = drawAniFunc2,childNum = 10,rotation = value.rotation,delay=0.1 ,startIdx=0, blendInfo={GL_SRC_ALPHA,GL_ONE},isOne=true,anchorCcp=ccp(0.2,0.5)})
            end
        else
            local drawAni = G_addOneEff(self.effectLayer,value.pos,8,"acTycj_effect2_1_",{delayTime1 = value.delaytime,callBack = drawAniFunc,childNum = 10,rotation = value.rotation,delay=0.1 ,startIdx=0, blendInfo={GL_SRC_ALPHA,GL_ONE},isOne=true,anchorCcp=ccp(0.2,0.5)})
            if key >= size then
                self.twoFlag = true
                self.drawIndex = 1
                if self.lotteryIndex ~= 1 then 
                    self:showDrawAni()
                end
            end
        end
    end
end

function acYjqxTab1:showRewardEffect()
    local node = self.proItem[self.lotteryIndex].item
    -- local rdList = FormatItem(self.vo.acCfg.pool,nil,true)
    -- local temp = {rdList[self.lotteryIndex]}
    -- G_showRewardTip(temp,true)
    FormatItem2(self.reward,true,true)
    if node then
        -- self.rewardEffect:setVisible(true)
        local x = node:getPositionX()
        local y = node:getPositionY()
        local function aniFucn()
            self.isClick = true
            self.isJumpAni = false
            self:setMaskLayer(false)
        end
        local rewardEffect  = G_addOneEff(self.bgLayer,ccp(x,y),10,"ac_yjqx_eff_reward_",{callBack =  aniFucn ,childNum = 10,delay=0.1 ,startIdx=1, blendInfo={GL_SRC_ALPHA,GL_ONE},isOne=true,anchorCcp=ccp(0.5,0.5)})
    end
    self:updateUI()
end

function acYjqxTab1:dispose()
    self.proItem = {}
    self.boxNodeArr = {}
    self.proItem = {}
    self.effectNodeArr = {}
    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer=nil
    end

    if self.plistTb then
        for k, v in pairs(self.plistTb) do
            G_rp(v)
        end
    end

    if self.vo and self.vo.appear and self.vo.appear >= 3 then
        G_rj("public/acYjqx/ac_yjqx_tableBg_v"..self.vo.appear..".png")
    end
    G_rp("public/acTycj/acTycjImage2")
end
