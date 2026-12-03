acCwzsTab1={}

function acCwzsTab1:new()
    local nc = {}
    setmetatable(nc, self)
	self.__index=self
    self.qNodeArr = {{},{},{}}
    self.rdIndex = 1
    self.isClick = true
    self.isJumpAni = false
    self.costLbArr = {}
    G_ap("public/acFsjnl/acFsjnlImage1")      
    G_ap("public/acQcbs/acQcbs")       --抽奖记录图标
    G_ap("public/acJlby")              --10连抽 结果面板
	return nc
end	

function acCwzsTab1:init(layerNum, parent)
    self.bgLayer = CCLayer:create()
    self.layerNum = layerNum
    self.parent = parent
    self:initTableView()
    return self.bgLayer
end

function acCwzsTab1:initTableView()
    self.vo = acCwzsVoApi:getAcVo()
    local bgPic = "public/acCwzs/ac_cwzs_bg.jpg"
    local xxBkg =CCSprite:create(bgPic)
    xxBkg:setAnchorPoint(ccp(0.5,1))
    xxBkg:setPosition(G_SW / 2,G_SH- 79)
    self.bgLayer:addChild(xxBkg)
    self.bkg = xxBkg

    self.rewardPos = 1
    self.quanIndex = self.vo.q

    local quanArr = {
        {   
            max= 6,
            pos = {320.5,591},
            img = "ac_cwzs_q3_1.png",
            imgl = "ac_cwzs_q3_2.png",
            imgg = "ac_cwzs_q3_glow.png",
            rd = FormatItem(self.vo.acCfg.p1,nil,true),
            rdPos = {ccp(321,825),ccp(531.5,692),ccp(532,490),ccp(325.5,357),ccp(112,488),ccp(112.5,692)}
        },    --外圈
        {   
            max= 4,
            pos = {320.5,591},
            img = "ac_cwzs_q2_1.png",
            imgl = "ac_cwzs_q2_2.png",
            imgg = "ac_cwzs_q2_glow.png",
            rd = FormatItem(self.vo.acCfg.p2,nil,true),
            rdPos = {ccp(222.5,671),ccp(417.5,672),ccp(420.5,513),ccp(221.5,513)}

        },    --中圈
        {
            pos = {320.5,591},
            img = "ac_cwzs_q1_1.png",
            imgl = "ac_cwzs_q1_2.png",
            rd = FormatItem(self.vo.acCfg.centerReward,nil,true),
            rdPos = {ccp(321.5,591)}
        },    --内圈
    }

    for i=1,#quanArr do
        local glow
        local cfg = quanArr[i]
        local istr = i == self.quanIndex and cfg.img or cfg.img
        local jjsp = G_addSp(self.bkg,ccp(cfg.pos[1],cfg.pos[2]),istr,{tag = i,callFun=nil,anchorCcp = ccp(0.5,0.5),touchNum = 10 - i})
        --光圈
        if cfg.max then
            local ron = 360 / cfg.max
            for j =1,cfg.max do
                local ro = j * ron - ron
                glow = G_addSp(self.bkg,ccp(cfg.pos[1],cfg.pos[2]),cfg.imgg,{tag = i,callFun=nil,anchorCcp = ccp(0.5,0.5),touchNum = 10 - i})
                glow:setRotation(ro)
                glow:setOpacity(0)
                self.qNodeArr[i][j] = {glow = glow}
                if i == self.quanIndex and j == 1 then
                    glow:setOpacity(255)
                end
            end
        end
        --奖励
        local iW = i == 3 and 75 or 60
        for k, v in pairs(cfg.rd) do
            local item = G_addItem(self.bkg,self.layerNum,cfg.rdPos[k],iW,v,{touchNum = 3,isShowNum = true,anchorCcp = ccp(0.5,0.5)})
        end
    end
    self:initDrawBtn()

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

    self:tempFuncDJ(self.curIndex or 1)
end

function acCwzsTab1:initDrawBtn()
    local drawFunc = function(tag)
        if G_checkClickEnable()==false then
            do
                return
            end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        local idx = tag == 1 and 1 or 2
        local data = self.costLbArr[idx]
        if data then
            local pnum = acCwzsVoApi:getProNum(data.key)
            if pnum < data.need then
                G_showTipsDialog(getlocal("ac_wxtm_lb3"))
                do return end
            end
        end
       
        if not self.isClick then
            return 
        end
        self:startLottery(tag)
    end
    for i = 1,2 do
        local isOne = i == 1
        local num = isOne and 1 or 10
        local x = isOne and G_SW / 2 - 61 - 78 or G_SW / 2 + 61 + 78
        local bstr = isOne and "newUI_btn5.png" or "newUI_btn4.png"
        local rd = isOne and FormatItem(self.vo.acCfg.spinProp)[1] or FormatItem(self.vo.acCfg.tSpinProp)[1]
        local oneBtn = G_addBtn(self.bgLayer, self.layerNum, ccp(x,50), getlocal("ac_cwzs_draw_btn",{rd.num}), bstr, bstr, drawFunc, {tag = num,anchorCcp=ccp(0.5,0)})
        local se_node_gem = G_addNode(oneBtn, ccp(0, G_getH(oneBtn) + 15), {
            anchorCcp = ccp(0.5, 0.5),
            tag = num,
        })
        local sp_sel = G_addSp(se_node_gem, ccp(0, 0), rd.pic, {
            layerNum = self.layerNum,
            anchorCcp = ccp(0, 0.5),
            scale = 0.5,
        })
        local lb_gem = G_addLb(se_node_gem, ccp(G_getPx(sp_sel) + G_getW(sp_sel, true), 0), "", G_getLS(20, 20), {
            fColor = ccc3(168, 168, 168),
            anchorCcp = ccp(0, 0.5)
        })
        self.costLbArr[i] = {node_gem= se_node_gem,lb = lb_gem,need = rd.num,key = rd.key}
        se_node_gem:setContentSize(CCSizeMake(G_getW(sp_sel, true) + G_getW(lb_gem), 1))
        se_node_gem:setPositionX(G_getW(oneBtn) * 0.5)
    end

    --抽奖记录
    local function recordFunc()
        if G_checkClickEnable()==false then
            do
                return
            end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end

        local function callback(fn,data)
            local ret,sData = base:checkServerData(data)
            if ret == true then
                if sData.data then
                    if G_checkCanRrefreshAfterRequest(self,{layerType="CCLayer"})== true then
                        require "luascript/script/game/scene/gamedialog/activityAndNote/acCwzsLogSD"
                        local td=acCwzsLogSD:new()
                        local params = {layerNum=self.layerNum + 1, parent=self, titleStr=getlocal("ac_lpbx_record_title"), width=530, height=650, logList=sData.data.log}
                        td:init(params)
                    end
                end
            end
        end
        socketHelper:cwzs_getlog(callback)
    end
    local recordBtn = G_addBtn(self.bgLayer,self.layerNum, ccp(G_SW- 26, G_SH- 222),"","ac_qcbs_log.png","ac_qcbs_log.png",recordFunc,{anchorCcp=ccp(1,1), touchNum=7,childNum = 2})
end

--点击跳过
function acCwzsTab1:clickMaskFunc()
    if self.isJumpAni then
        return 
    end
    self.isJumpAni = true

    self.curIndex = 1
    self.bgLayer:stopAllActions()

    self:removeBigEffect()
   
    if self.rewardData then
        local size = SizeOfTable(self.rewardData)
        if size > 1 then
            self:showRewardPanel(self.rewardData)
        end
        local rdata = self.rewardData[size]
        local qindex = rdata[2]
        local pos = rdata[4]

        local addReward = function()
            if size <= 1 then
               FormatItem2(rdata[1],nil,true)
            end
        end

        if qindex == 3 then
            self.isClick = true
            addReward()
            self:setMaskLayer(false)
            self:tempFuncDJ(1)
            return
        end
        local glow = self.qNodeArr[qindex][pos].glow
        glow:stopAllActions()
        glow:setOpacity(255)
        local effback= function()
            self.isClick = true
            glow:setOpacity(0)
            addReward()
            self:setMaskLayer(false)
            self:tempFuncDJ(pos)
        end
        G_addOneEff(self.bkg,ccp(G_getPx(glow),G_getPy(glow)),8,"ac_cwzs_q" .. qindex .."_eff",{callBack = effback,isOne=true, blendInfo={GL_SRC_ALPHA, GL_ONE},rotation = glow:getRotation()})
    end

end

function acCwzsTab1:removeBigEffect()
    if tolua.isnull(self.bigEffect) == false then
        self.bigEffect:removeFromParentAndCleanup(true)
        self.bigEffect = nil
    end
end

function acCwzsTab1:showRewardPanel(retData)
    local drawInfo = retData
    -- 奖励
    local rewards = {}
    for k, v in pairs(drawInfo) do
        if next(v) then
            table.insert(rewards, FormatItem(v[1])[1])
        end
    end
    local drawNum = #drawInfo

    FormatItem2(rewards, nil, false, nil, nil, nil, true)

    if self.drawBkg then
        self.drawBkg:removeFromParentAndCleanup(true)
        self.drawBkg = nil
    end
    self.drawBkg = G_addScale9Sp(self.bgLayer, ccp(G_SW*0.5, G_SH*0.5), "BlackAlphaBg.png", CCRect(9, 9, 2, 2), CCSizeMake(G_SW, G_SH), {anchorCcp=ccp(0.5, 0.5), childNum=30, layerNum=self.layerNum, touchNum=10, callFun=function()
            if self.drawBkg then
                self.drawBkg:removeFromParentAndCleanup(true)
                self.drawBkg = nil
            end
        end})
    local iw = 100
    local iconInterval = 20
    local tempRNum = math.min(5, #rewards)

    local rBg = G_addSp(self.drawBkg, ccp(G_SW*0.5, G_SH*0.5+168), "ac_jlby_bkg4.png", {anchorCcp=ccp(0.5, 0.5), childNum=0})
    local rTilteLb = G_addLb(rBg, ccp(G_getW(rBg)*0.5, G_getH(rBg)-92), getlocal("ac_cwzs_draw_btn",{drawNum}), G_getLS(30,20), {anchorCcp=ccp(0.5, 0.5)})
    local beginX = drawNum == 1 and G_SW*0.5 or ((G_getW(rBg) - (iw+iconInterval)*tempRNum + iconInterval)/2 + iw/2)

    for i = 1, #rewards, 1 do
        local iconX = beginX + (i-1)%tempRNum * (iconInterval+iw)
        local iconY = i > 5 and G_getH(rBg)-285 or G_getH(rBg)-170
        if drawNum <= 1 then
            iconY = G_getH(rBg)-220
        end
        G_addItem(rBg, self.layerNum, ccp(iconX, iconY), iw, rewards[i], {anchorCcp=ccp(0.5,0.5),touchNum=2,isShowNum=true})
    end
end

function acCwzsTab1:setMaskLayer(able)
    self.maskLayer:setVisible(able)
    if able then
        self.maskLayer:setPosition(ccp(0,0))
    else
        self.isJumpAni = false
        self.maskLayer:setPosition(ccp(9999,0))
    end
end

function acCwzsTab1:startLottery(tag)
    self.rdIndex = 1
    self.isClick = false

    local function randBack(fn, data)
        local ret,sData=base:checkServerData(data)
        if ret==true and sData.data then
            self:setMaskLayer(true)
            acCwzsVoApi:updateData(sData.data.cwzs) 
            self.rewardData = sData.data.cwzs.reward
            local num = 0
            if self.rewardData then
                for k, v in pairs(self.rewardData) do
                    local data = FormatItem(v[1],nil,true)[1]
                    if data and data.key == "gems" then
                        num = num + data.num
                    end
                end
                playerVoApi:setGems(playerVoApi:getGems()+num)
            end
            self:startDraw()
            self:updateUI()
        else
            self:setMaskLayer(false)
        end
    end
    socketHelper:cwzs_lottery(tag,randBack)
end

function acCwzsTab1:startDraw()
    self.bgLayer:stopAllActions()

    self.quanIndex = self.rewardData[self.rdIndex][2]
    self.rewardPos = self.rewardData[self.rdIndex][4]
    self.rewardNum = self.quanIndex == 1 and 6 or 4

    if self.quanIndex == 3 then
        local aaa = 1
    end

    if self.quanIndex == 3  then
        if SizeOfTable(self.rewardData) == 1 then
            if not self.bigEffect then
                self.bigEffect = G_addOneEff(self.bkg,ccp(321.5,591),10,"ac_cwzs_q3_eff",{callBack = effBack,isOne=false,tag = 1111,blendInfo={GL_SRC_ALPHA, GL_ONE}})
            end
        end
        if SizeOfTable(self.rewardData) > 1 then -- 10连抽 加个🥸处理
            G_DelayTime(self.bgLayer,function ()
                self:checkResult()
            end,0.5)
        else
            self:checkResult()
        end
    else
        local index = self.curIndex or 1;
        if index == 1 and self.quanIndex ~= 3 then
            self.qNodeArr[self.quanIndex][1].glow:setOpacity(255);
        end
        if self.quanIndex == 2 then
            if self.qNodeArr[1][index] then
                self.qNodeArr[1][index].glow:setOpacity(0);
            end
        end
        if self.quanIndex == 1 then
            if self.qNodeArr[2][index] then
                self.qNodeArr[2][index].glow:setOpacity(0);
            end
        end
        self:tempFunc(index,0.3,0)
    end
end

function acCwzsTab1:tempFunc(index,time,curCount)
    if self.isJumpAni then  --已经跳过动画了
        return 
    end
    local rewardNum = self.rewardNum   -- 奖项数量
    if curCount == 0 then
        time = 0
    end
    local delay = CCDelayTime:create(time)  -- 延迟时间
    -- 回调函数，用来执行旋转和控制时间间隔
    local callBack = CCCallFunc:create(function()
        -- 控制箭头旋转
        -- self.qNodeArr[self.quanIndex][index].glow:setVisible(false);
        -- self.qNodeArr[self.quanIndex][index].glow:setVisible(true);
        self:showSpOpi(self.qNodeArr[self.quanIndex][index].glow,curCount)
        index = (index % rewardNum) + 1 ;
        -- 第一圈：间隔保持为 0.3
        if curCount < rewardNum then
            time = 0.3  -- 第一圈固定为 0.3 秒
        -- 第二圈和第三圈开始，逐步减少间隔
        elseif curCount < rewardNum * 2 then
            time = time - 0.1
            if time < 0.1 then
                time = 0.1
            end
        else
            -- 判断是否进入中奖判定阶段
            if index == self.rewardPos then  
                self.curIndex = index
                local glow = self.qNodeArr[self.quanIndex][index].glow
                glow:stopAllActions()
                glow:setOpacity(255)
                
                local effback= function()
                    glow:setOpacity(0)
                    local able = self:checkResult()
                    if not able then
                        return
                    end
                end
                G_addOneEff(self.bkg,ccp(G_getPx(glow),G_getPy(glow)),8,"ac_cwzs_q" .. self.quanIndex .."_eff",{callBack = effback,isOne=true, blendInfo={GL_SRC_ALPHA, GL_ONE},rotation = glow:getRotation()})
                return;
            end
        end
        -- 更新旋转次数
        curCount = curCount + 1
        -- 递归调用：根据当前间隔再次执行旋转
        self:tempFunc(index,time, curCount)
    end)

    -- 创建延迟和回调的动作序列
    local seq = CCSequence:createWithTwoActions(delay, callBack)
    -- 执行动作序列
    self.bgLayer:runAction(seq)
end

function acCwzsTab1:checkResult()
    self.bgLayer:stopAllActions();
    self:removeBigEffect()

    local effBack = function()
        self.rdIndex = self.rdIndex + 1
        if self.rdIndex > SizeOfTable(self.rewardData) then
            self.isClick = true
            self:setMaskLayer(false)
            local tnum = self.curIndex or 1
            if self.qNodeArr[self.quanIndex][tnum] then
                self.qNodeArr[self.quanIndex][tnum].glow:setVisible(true);
            end
            self:tempFuncDJ(tnum)
            local size = SizeOfTable(self.rewardData)
            if size > 1 then
                self:showRewardPanel(self.rewardData)
            end
            return false
        else
            self:startDraw()
        end
    end
    if self.rewardData then
        local rdata = self.rewardData[self.rdIndex]
        FormatItem2(rdata[1],nil,true)
        if rdata[2] and rdata[2] == 3 then  --中心奖励
            self.curIndex = 1
            G_addOneEff(self.bkg,ccp(321.5,591),10,"ac_cwzs_change_eff",{callBack = effBack,isOne=true, blendInfo={GL_SRC_ALPHA, GL_ONE}})
        elseif rdata[2] and rdata[3] then
            -- if rdata[2] ~= rdata[3] then    --进圈或者出圈了 
            if rdata[3] == 2 then    --只有进圈 或者大奖之后的出圈 才播放奖励 
                G_addOneEff(self.bkg,ccp(321.5,591),10,"ac_cwzs_change_eff",{callBack = effBack,isOne=true, blendInfo={GL_SRC_ALPHA, GL_ONE}})
            else
                effBack()
            end
            self.curIndex = 1
        end
    end
end

--待机动画
function acCwzsTab1:tempFuncDJ(index,time)
    if not self.isClick then
        -- self.curIndex = 1
        return
    end
    self.quanIndex = self.vo.q
    if self.quanIndex == 3 then
        if not self.bigEffect then
            self.bigEffect = G_addOneEff(self.bkg,ccp(321.5,591),10,"ac_cwzs_q3_eff",{callBack = effBack,isOne=false,tag = 1111,blendInfo={GL_SRC_ALPHA, GL_ONE}})
        end
        return
    end
    self.rewardNum = self.quanIndex == 1 and 6 or 4
    index = index > self.rewardNum and self.rewardNum or index
    local rewardNum = self.rewardNum   -- 奖项数量
    local delay = CCDelayTime:create(1)  -- 延迟时间
    -- 回调函数，用来执行旋转和控制时间间隔
    local callBack = CCCallFunc:create(function()
        -- 控制箭头旋转
        -- self:showSpOpi(self.qNodeArr[self.quanIndex][index].glow)
        self.qNodeArr[self.quanIndex][index].glow:setVisible(false);
        index = (index % rewardNum) + 1 ;
        self.curIndex = index
        self.qNodeArr[self.quanIndex][index].glow:setOpacity(255)
        self.qNodeArr[self.quanIndex][index].glow:setVisible(true);
        -- 递归调用：根据当前间隔再次执行旋转
        self:tempFuncDJ(index,1)
    end)
    -- 创建延迟和回调的动作序列
    local seq = CCSequence:createWithTwoActions(delay, callBack)
    -- 执行动作序列
    self.bgLayer:runAction(seq)
end

function acCwzsTab1:showSpOpi(target,curCount)
     -- 从 0.2 到 1，持续时间 0.2 秒
     if curCount ~= 0 then
        target:setOpacity(51)  -- 设置初始透明度为 0.2 (255 * 0.2 = 51)
     end
     target:setVisible(true)
     local fadeIn = CCFadeTo:create(0.2, 255)  -- 透明度从 0.2 到 1，CCFadeTo 用于设置透明度
     -- 保持透明度为 1，持续时间 0.1 秒
     local hold = CCDelayTime:create(0.1)
 
     -- 从 1 到 0，持续时间 0.2 秒
     local fadeOut = CCFadeTo:create(0.2, 0)  -- 透明度从 1 到 0
 
     local seq1 = G_getActionSequence({fadeIn,hold,fadeOut})
     -- 执行动画
     target:runAction(seq1)
end

function acCwzsTab1:updateUI()
    for k, v in pairs(self.costLbArr) do
        local pnum = acCwzsVoApi:getProNum(v.key)
        local color = pnum < v.need and G_ColorRed or G_ColorWhite
        v.lb:setColor(color)
        v.lb:setString(v.need .. "/" .. pnum)
        v.node_gem:setContentSize(CCSizeMake(50 + G_getW(v.lb), 1))
        v.node_gem:setPositionX(78)
    end
end

function acCwzsTab1:dispose()
    G_rj("public/acCwzs/ac_cwzs_bg.jpg")
    G_rp("public/acQcbs/acQcbs")       --抽奖记录图标
    G_rp("public/acFsjnl/acFsjnlImage1")   
    G_rp("public/acJlby")              --10连抽 结果面板
    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer=nil
    end
end
