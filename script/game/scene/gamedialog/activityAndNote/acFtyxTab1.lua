acFtyxTab1=commonDialog:new()

function acFtyxTab1:new()
    local nc = {}
    setmetatable(nc, self)
	self.__index=self
    self.report = {}
    self.drawIndex = 1
    self.luckyIndex = 1
    self.isJumpAni = false --跳过动画
	return nc
end	

function acFtyxTab1:init(layerNum, parent)
    self.bgLayer = CCLayer:create()
    self.layerNum = layerNum
    self.parent = parent
    self.vo = acFtyxVoApi:getAcVo()
    self:initTableView()
    return self.bgLayer
end

function acFtyxTab1:initTableView()
    self.drawLayer=CCLayer:create()
    self.drawLayer:setContentSize(CCSizeMake(G_SW,300))
    self.drawLayer:setPosition(0,0)
    self.bgLayer:addChild(self.drawLayer)
    --抽奖记录按钮
    local function jumpFunc()
        self:clickRecordBack()
    end
    local btn_record,btn_recordMenu = G_addBtn(self.bgLayer, self.layerNum + 10, ccp(G_SW - 38, G_SH- 230), "", "ac_ftyx_record.png", "ac_ftyx_record.png", jumpFunc, {anchorCcp=ccp(0.5, 0.5),childNum = 10})
    self.btn_tjlbMenu = btn_record

    local function goldFunc()

    end
    --钻石池 
    local btn_gold,btn_goldMenu = G_addBtn(self.bgLayer, self.layerNum, ccp(G_SW - 130, 356), "", "ac_ftyx_zsc.png", "ac_ftyx_zsc.png", goldFunc, {anchorCcp=ccp(0.5, 0.5),childNum = 10})
    self.goldFloor = G_addSp(btn_gold,ccp(G_getW(btn_gold) / 2,30),"ac_ftyx_zsd.png",{anchorCcp = ccp(0.5,0.5)})
    self.goldEffect = G_addOneEff(btn_gold, ccp(180,120), 9, "ac_ftyx_eff_gn_", {delay = 0.1, childNum=3, startIdx = 0,scale=1,blendInfo={GL_SRC_ALPHA,GL_ONE}})
    self.btn_gold = btn_gold
    --飞艇icon 
    local vo = acFtyxVoApi:getAcVo()
    local shipIcon = G_showAirShip(self.vo.acCfg.showAirship,nil,false,false,nil)
    shipIcon:setScale(0.8)
    shipIcon:setPosition(ccp(G_SW /2,G_SH - 410))
    if vo and vo.appear and vo.appear == 2 then
        shipIcon:setPositionX(G_SW /2+20)
    end
    self.bgLayer:addChild(shipIcon)

    local giftEffect = G_addOneEff(shipIcon, ccp(G_getW(shipIcon) / 2,G_getH(shipIcon) / 2), 9, "ac_ftyx_eff_gift", {startIdx = 0,delay = 0.1, childNum=3, scale=1,blendInfo={GL_SRC_ALPHA,GL_ONE}})
    self:giftIconAni(shipIcon)

     --宝箱按钮
     local function jumpFunc1()
        self:clickRewardPreView()
    end
    local btn_Box,btn_BoxMenu = G_addBtn(self.bgLayer, self.layerNum, ccp(0,311), "", "ac_ftyx_ljcj.png", "ac_ftyx_ljcj.png", jumpFunc1, {anchorCcp=ccp(0, 0.5),childNum = 10})
    self.boxEffect = G_addOneEff(btn_Box, ccp(55,64), 10, "ac_ftyx_eff_box_", {delay = 0.1, childNum=3, scale=1,blendInfo={GL_SRC_ALPHA,GL_ONE}})


    --宝箱进度条
    local cur,max = acFtyxVoApi:getDrawProRewardNum()
    local boxTips = G_addWrapLb(btn_Box,ccp(105,G_getH(btn_Box) - 42),getlocal("ac_ftyx_box_tips"),G_getLS(18,16),275,{anchorCcp=ccp(0, 0),lbType="left",lbTypeV="bottom"})
    self.boxProLb = G_addLb(btn_Box,ccp(105,G_getPy(boxTips) - 9),cur .."/" .. max,18,{anchorCcp=ccp(0, 0.5)})
    AddProgramTimer(btn_Box,ccp(225,G_getH(btn_Box) -65),101,102,nil,"ac_ftyx_pro_1.png","ac_ftyx_pro_2.png",103)
    self.timerSprite = tolua.cast(btn_Box:getChildByTag(101),"CCProgressTimer")
    self.timerSprite:setPercentage(cur / max * 100)

    --刮刮卡区域
    local ggl = G_addSp(self.drawLayer,ccp(G_SW / 2,191),"ac_ftyx_ggl_1.png",{anchorCcp = ccp(0.5,0.5)})
    --奖励节点
    local rewardNode = CCNode:create()
    rewardNode:setAnchorPoint(ccp(0.5,0.5))
    rewardNode:setPosition(ccp(G_getW(ggl) / 2,G_getH(ggl) / 2))
    rewardNode:setContentSize(CCSizeMake(G_getW(ggl),G_getH(ggl)))
    ggl:addChild(rewardNode)
    self.rewardNode = rewardNode
    
    local gglleft = G_addSp(ggl,ccp(85,G_getH(ggl) / 2),"ac_ftyx_ggl_l.png",{anchorCcp = ccp(0.5,0.5)})
    local gglRight = G_addSp(ggl,ccp(343,G_getH(ggl) / 2),"ac_ftyx_ggl_r.png",{anchorCcp = ccp(0.5,0.5)})
    local gglleftLb = G_addWrapLb(gglleft,ccp(G_getW(gglleft) / 2,G_getH(gglleft) - 14),getlocal("ac_ftyx_ggl_reward_tips1"),G_getLS(20,16),90,{anchorCcp=ccp(0.5, 0.5),lbType = "center"})
    local gglRightLb = G_addWrapLb(gglRight,ccp(G_getW(gglRight) / 2,G_getH(gglleft) - 14),getlocal("ac_ftyx_ggl_reward_tips2"),G_getLS(20,16),350,{anchorCcp=ccp(0.5, 0.5),lbType = "center"})
    self.gglleft = gglleft
    self.gglRight = gglRight

    local function drawBtn1Callback1(idx)
        self:clickDrawBack(idx)
    end
    local one = acFtyxVoApi:getDrawPostNum(1)
    local drawBtn1,drawLable1=GetButtonItem("newUI_btn5.png","newUI_btn5.png","newUI_btn5.png",drawBtn1Callback1,1,getlocal("ac_ftyx_lottery_num1"),G_getLS(22,20),7)
    drawBtn1:setAnchorPoint(ccp(0.5,0.5))
    drawBtn1:setDisabledImage(nil)
    drawBtn1:setSelectedImage(nil)
    local bigRewardMenu1=CCMenu:createWithItem(drawBtn1)
    bigRewardMenu1:setTouchPriority(-(self.layerNum-1)*20-4)
    bigRewardMenu1:setPosition(ccp(185,65))
    self.drawLayer:addChild(bigRewardMenu1)
    local goldSp1 = G_addSp(drawBtn1, ccp(G_getW(drawBtn1)/ 2 - 20,G_getH(drawBtn1) - 4), "IconGold.png", {anchorCcp=ccp(0.5, 0)})
    local goldLb1 = G_addLb(drawBtn1, ccp(G_getW(drawBtn1)/ 2 + 10,G_getH(drawBtn1)),one,G_getLS(22,20),{anchorCcp=ccp(0.5, 0)})

    local ten = acFtyxVoApi:getDrawPostNum(10)
    local drawBtn10,drawLable10=GetButtonItem("newUI_btn4.png","newUI_btn4.png","newUI_btn4.png",drawBtn1Callback1,10,getlocal("ac_ftyx_lottery_num10"),G_getLS(22,20),7)
    drawBtn10:setAnchorPoint(ccp(0.5,0.5))
    drawBtn10:setDisabledImage(nil)
    drawBtn10:setSelectedImage(nil)
    local bigRewardMenu10=CCMenu:createWithItem(drawBtn10)
    bigRewardMenu10:setTouchPriority(-(self.layerNum-1)*20-4)
    bigRewardMenu10:setPosition(ccp(465,65))
    self.drawLayer:addChild(bigRewardMenu10)
    local goldSp10 = G_addSp(drawBtn10, ccp(G_getW(drawBtn10)/ 2 - 20,G_getH(drawBtn10) - 4), "IconGold.png", {anchorCcp=ccp(0.5, 0)})
    local goldLb10 = G_addLb(drawBtn10, ccp(G_getW(drawBtn10)/ 2 + 10,G_getH(drawBtn10)),ten,G_getLS(22,20),{anchorCcp=ccp(0.5, 0)})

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

function acFtyxTab1:giftIconAni(shipIcon)
    local move1 = CCMoveBy:create(1,ccp(0,5))
    local move2 = CCMoveBy:create(1,ccp(0,-5))
    local acArr = CCArray:create()
    acArr:addObject(move1)
    acArr:addObject(move2)
    local seq = CCSequence:create(acArr)
    local repeatForever = CCRepeatForever:create(seq)
    shipIcon:runAction(repeatForever)
end

--刷新界面
function acFtyxTab1:updateUI()
    local cur,max = acFtyxVoApi:getDrawProRewardNum()
    self.boxProLb:setString(cur .."/" .. max)

    --进度奖励进度条
    self.timerSprite:setPercentage(cur / max * 100)
    --公共钻石数量
    self:createGemNum()
    local cur,max = acFtyxVoApi:getDrawProRewardNum()
    self.boxEffect:setVisible(cur >= max)
end

function acFtyxTab1:createGemNum()
    local x,y = G_getW(self.goldFloor)/ 2,G_getH(self.goldFloor) / 2
    if self.goldFloor then
        self.goldFloor:removeAllChildrenWithCleanup(true)
    end
    local vo = acFtyxVoApi:getAcVo()
    local num = vo.pg or 0
    local spPic = "vipDaily_number_"
    local sx = 40
    local len = string.len(num)
    for i=1,len do
        local scaleValue = 0.8
        local picStr=spPic..string.sub(num, i, i)..".png"
        local sp2=G_addSp(self.goldFloor, ccp(sx,y), picStr, {anchorCcp=ccp(0, 0.5), scale=scaleValue})
        sx = sp2:getPositionX()+sp2:getContentSize().width*scaleValue
    end
end

--抽奖记录
function acFtyxTab1:clickRecordBack()
    local params = {
        layerNum = self.layerNum + 1,
    }
    acFtyxVoApi:showRecordDialog(params)
end

--奖励预览或者领取进度奖励
function acFtyxTab1:clickRewardPreView()
    local cur,max = acFtyxVoApi:getDrawProRewardNum()
    if cur >= max then      --领取进度奖励
        local function callback(data)
            if G_checkCanRrefreshAfterRequest(self,{layerType="CCLayer"})== true then
                FormatItem2(data, true, true)
                self:updateUI()
            end
        end
        acFtyxVoApi:getExtrareward(callback)
    else
        local params = {
            layerNum = self.layerNum + 1,
        }
        acFtyxVoApi:showDrawRewardDialog(params)
    end
end

--抽奖
function acFtyxTab1:clickDrawBack(idx)
    local function onConfirm()
        self.gglleft:setVisible(true)
        self.gglRight:setVisible(true)
       
        local function errorBack()
            self:setMaskLayer(false)
        end
        local function callback(report)
            self.isJumpAni = false
            G_dadian2("ac_ftyx_lottery_" .. idx)        --抽奖打点
            playerVoApi:setGems(playerVoApi:getGems()- acFtyxVoApi:getDrawPostNum(idx))
            if G_checkCanRrefreshAfterRequest(self,{layerType="CCLayer"})== true then
                self:setMaskLayer(true)
                self.report = report
                self.idx = idx
                self:createReward(report)
                -- self:updateUI()
            end
        end
        acFtyxVoApi:ftyxLottery(idx,callback,errorBack)
    end
    local postNum = acFtyxVoApi:getDrawPostNum(idx)
    local tipStr = getlocal("ac_ftyx_lottery_tips",{[1] = postNum,[2] = idx})
    G_checkGem(postNum,tipStr,self.layerNum + 1,onConfirm)
end

function acFtyxTab1:setMaskLayer(able)
    self.maskLayer:setVisible(able)
    if able then
        self.maskLayer:setPosition(ccp(0,0))
    else
        self.maskLayer:setPosition(ccp(9999,0))
    end
end

function acFtyxTab1:showLuckDialog(luckyList,endBack)
    local params = {
        layerNum = self.layerNum + 1,
        dataTb = luckyList,
        closeCallBack = function()
            if endBack then
                endBack()
            end
        end
    }
    acFtyxVoApi:showDrawLuckyDialog(params)
end

function acFtyxTab1:showLuckDialog1(luckyList,endBack)
   
    local params = {
        layerNum = self.layerNum + 1,
        dataTb = luckyList[self.luckyIndex],
        closeCallBack = function()
            playerVoApi:setGems(playerVoApi:getGems()+luckyList[self.luckyIndex][2])
            self.luckyIndex = self.luckyIndex + 1
            if luckyList[self.luckyIndex] then
                local function callback()
                    self:showLuckDialog1(luckyList,endBack)
                end
                local delay=CCDelayTime:create(0.7)
                local callFunc1=CCCallFuncN:create(callback)
                local acArr1=CCArray:create()
                acArr1:addObject(delay)
                acArr1:addObject(callFunc1)
                local seq1=CCSequence:create(acArr1)
                self.bgLayer:runAction(seq1)
            else
             
                self:setMaskLayer(false)
                if endBack then
                    endBack()
                end
            end
        end
    }
    acFtyxVoApi:showDrawLuckyDialog(params)
end

--创建奖励
function acFtyxTab1:createReward(report)
    if self.isJumpAni then
        return
    end
    self.gglleft:setVisible(false)
    if self.rewardNode then
        self.rewardNode:removeAllChildrenWithCleanup(true)
    end
    local rewardData = report[self.drawIndex]
    local icon,iconScale
    if rewardData and rewardData[1] then
        local data = rewardData[1]
        local rd = FormatItem(data, nil, true)
        if self.idx <= 1 then --单抽单独弹
            FormatItem2(data, true, true)
        end
        icon,iconScale= G_getItemIcon(rd[1],80,true,self.layerNum)
        icon:setTouchPriority(-(self.layerNum-1)*20-20)
        icon:setPosition(ccp(85,77))
        icon:setVisible(false)
        self.rewardNode:addChild(icon)
        
        local numLb=GetTTFLabel("x"..FormatNumber(rd[1].num),22/iconScale)
        numLb:setAnchorPoint(ccp(1,0))
        numLb:setTag(88)
        numLb:setPosition(icon:getContentSize().width-5,5)
        icon:addChild(numLb)

    end
    self.icon = icon

    local index = 0
    local offsetX = 228
    self.luckyArr = {}
    if rewardData and rewardData[2] then
        local luckyData = acFtyxVoApi:splitLuckyData(rewardData[2].ftyx)
        for key, value in pairs(luckyData) do
            local x = index * (90 + 30) + offsetX
            local str = "ac_ftyx_" .. value ..".png"
            local sp = G_addSp(self.rewardNode,ccp(x,G_getH(self.rewardNode) / 2),str,{anchorCcp = ccp(0.5,0.5)})
            sp:setVisible(false)
            index = index + 1
            self.luckyArr[index] = sp
        end
    end
    local lx,ly,rx,ry = G_getPx(self.gglleft),G_getPy(self.gglleft),G_getPx(self.gglRight),G_getPy(self.gglRight)
    local function leftEffectBack()
        local function rightEffectBack()
            --右侧抽奖动画播完了
        end
        self.rightEffect = G_addOneEff(self.rewardNode, ccp(rx,ry), 9, "ac_ftyx_eff_gr", {callBack = rightEffectBack,isOne = true,delay = 0.1, childNum=3, startIdx = 0,scale=1,blendInfo={GL_SRC_ALPHA,GL_ONE}})
        local function endBack()
            local luckyData = acFtyxVoApi:getLuckyData(report[self.drawIndex])
            -- luckyData = {1,1000}
            local function luckyOkBtnBack()
                self.drawIndex = self.drawIndex + 1
                if report[self.drawIndex] then
                    self.gglleft:setVisible(true)
                    self.gglRight:setVisible(true)
                    local delay = CCDelayTime:create(0.1)
                    local function call()
                        self:createReward(report)
                    end
                    local acArr = CCArray:create()
                    local call = CCCallFunc:create(call)
                    acArr:addObject(delay)
                    acArr:addObject(call)
                    local seq = CCSequence:create(acArr)
                    self.bgLayer:runAction(seq)
                else
                    if self.drawIndex >= 10 then        --十连抽最后展示结果面板
                    --     local params = {
                    --         layerNum = self.layerNum + 1,
                    --         dataTb = report,
                    --     }
                    --     acFtyxVoApi:showDrawResultDialog(params)
                        self:showResult()
                    else
                        self:updateUI()
                    end
                   
                    self.drawIndex = 1
                    self:setMaskLayer(false)
                    self.gglleft:setVisible(false)
                    self.gglRight:setVisible(false)
                end
            end
            if luckyData then  --如果有幸运组合弹出幸运组合的面板 
                local function gemBack()
                    playerVoApi:setGems(playerVoApi:getGems()+luckyData[2])
                    self:showLuckDialog(luckyData,luckyOkBtnBack)
                end
                self:showGemAni(gemBack)
            else
                luckyOkBtnBack()
            end
        end
        for i=1,#self.luckyArr do
            local sp = self.luckyArr[i]
            if i == 3 then
                self:showAni(sp,0.4 + ((i - 1) * 0.1),endBack)
            else
                self:showAni(sp,0.4 + ((i - 1) * 0.1))
            end
        end
        self.gglRight:setVisible(false) 
    end
    self.leftEffect = G_addOneEff(self.rewardNode, ccp(lx,ly), 9, "ac_ftyx_eff_gl", {callBack = leftEffectBack,isOne = true,delay = 0.1, childNum=3, startIdx = 0,scale=1,blendInfo={GL_SRC_ALPHA,GL_ONE}})
    self:showAni(icon,0.1)
    icon:setVisible(true)
end

--点击跳过
function acFtyxTab1:clickMaskFunc()
    if self.isJumpAni then
        return 
    end
    self.isJumpAni = true
    self.gglRight:setVisible(false)
    self.gglleft:setVisible(false)
    if tolua.isnull(self.leftEffect) == false then
        self.leftEffect:removeFromParentAndCleanup(true)
    end
    if tolua.isnull(self.rightEffect) == false then
        self.rightEffect:removeFromParentAndCleanup(true)
    end

    if tolua.isnull(self.goldJsEffect) == false then
        self.goldJsEffect:removeFromParentAndCleanup(true)
    end

    if self.rewardNode then
        self.rewardNode:removeAllChildrenWithCleanup(true)
    end
    local rewardData = self.report[self.idx]
    if rewardData and rewardData[1] then
        local data = rewardData[1]
        local rd = FormatItem(data, nil, true)
        local icon,iconScale= G_getItemIcon(rd[1],80,true,self.layerNum)
        icon:setTouchPriority(-(self.layerNum-1)*20-20)
        icon:setPosition(ccp(85,77))
        self.rewardNode:addChild(icon)
        local numLb=GetTTFLabel("x"..FormatNumber(rd[1].num),22/iconScale)
        numLb:setAnchorPoint(ccp(1,0))
        numLb:setTag(88)
        numLb:setPosition(icon:getContentSize().width-5,5)
        icon:addChild(numLb)
    end
    
    local index = 0
    local offsetX = 228
    if rewardData and rewardData[2] then
        local luckyData = acFtyxVoApi:splitLuckyData(rewardData[2].ftyx)
        for key, value in pairs(luckyData) do
            local x = index * (90 + 30) + offsetX
            local str = "ac_ftyx_" .. value ..".png"
            local sp = G_addSp(self.rewardNode,ccp(x,G_getH(self.rewardNode) / 2),str,{anchorCcp = ccp(0.5,0.5)})
            index = index + 1
        end
    end

    local luckyList = acFtyxVoApi:getLuckyListData(self.report)
    -- luckyList = {
    --     {1,1000},
    --     {2,2000},
    -- }
    local size = SizeOfTable(luckyList)        
    local function endBack()
        self:showResult()
    end
    if size > 0 then         --如果有幸运图标先展示幸运图标的弹窗
        if self.idx == 10 then    --如果是十连抽 展示最后的弹窗
            self:showLuckDialog1(luckyList,endBack)
        else                 --单抽无需展示最后的弹窗
            self:showLuckDialog1(luckyList)
        end
    else                     --咩有幸运图标十连直接展示最后的图标
        if self.idx == 10 then
            endBack()
        end
        self:updateUI()
        self.drawIndex = 1
        self.luckyIndex = 1
        self:setMaskLayer(false)
    end
    
end

function acFtyxTab1:showResult()
    local list = acFtyxVoApi:getRewardListData(self.report)
    FormatItem2(list, true, true)
    local params = {
        layerNum = self.layerNum + 1,
        dataTb = self.report,
        closeCallBack = function ()
            self.luckyIndex = 1
            self.drawIndex = 1
            self:updateUI()
        end
    }
    acFtyxVoApi:showDrawResultDialog(params)
end

function acFtyxTab1:showAni(node,time,endBack)
    local time = time or 0.4
    local delay = CCDelayTime:create(time)
    local function call()
        node:setVisible(true)
    end
    local call = CCCallFunc:create(call)
    local scale1 = CCScaleTo:create(1 / 30 * 5,1.15)
    local scale2 = CCScaleTo:create(1 / 30 * 10,1)
    local acArr = CCArray:create()
    acArr:addObject(delay)
    acArr:addObject(call)
    acArr:addObject(scale1)
    acArr:addObject(scale2)
    if endBack then
        local endback = CCCallFunc:create(endBack)
        acArr:addObject(endback)
    end
    local seq = CCSequence:create(acArr)
    node:runAction(seq)
end

--钻石动画
function acFtyxTab1:showGemAni(aniEndBack)
    local scale1 = CCScaleTo:create(1 / 30 * 2,0.85)
    local scale2 = CCScaleTo:create(1 / 30 * 3,1.15)
    local scale3 = CCScaleTo:create(1 / 30 * 10,1)
    local function endBack()
        self.goldJsEffect = G_addOneEff(self.btn_gold, ccp(160,160), 9, "ac_ftyx_eff_gs", {callBack = aniEndBack,isOne = true,delay = 0.1, childNum=3, startIdx = 0,scale=2,blendInfo={GL_SRC_ALPHA,GL_ONE}})
    end
    local endback = CCCallFunc:create(endBack)
    local acArr = CCArray:create()
    acArr:addObject(scale1)
    acArr:addObject(scale2)
    acArr:addObject(scale3)
    acArr:addObject(endback)
    local seq = CCSequence:create(acArr)
    self.btn_gold:runAction(seq)
end

function acFtyxTab1:dispose()
    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer=nil
    end
end
