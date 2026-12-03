acQbqqTab1=commonDialog:new()

function acQbqqTab1:new()
    local nc={}
    setmetatable(nc, self)
    self.__index=self
    return nc
end 

function acQbqqTab1:init(layerNum,parent)
    G_ap("public/acQcbs/acQcbs")       --抽奖记录图标
    G_ap("public/acCND21/acCND21")     --购买窃取道具
    self.bgLayer=CCLayer:create()
    self.layerNum=layerNum
    self.parent=parent
    self.qbNodeList = {}
    self.btnArr = {}
    self.rdNodeList = {}
    self.isAuto = false   --是否在自动窃取中
    self.isJumpAni = false  --是否跳过动画
    self.autoIndex = 1
    self.autoEffIndex = 1
    self.autoList = {}
    self.autoRdNumArr = {[1] = 0,[2] = 0,[3] = 0}  --自动窃取时记录每个品质的奖励数量
    self:initTableView()
    return self.bgLayer
end

function acQbqqTab1:initTableView()
    --道具
    self.vo = acQbqqVoApi:getAcVo()
    local drawProp = acQbqqVoApi:getAcCfg("drawProp")
    self.costData = FormatItem(drawProp,nil,true)[1]

    self:initTopProNode()
    self:initMidNode()
    self:initBottomNode()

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

function acQbqqTab1:tick()
end

function acQbqqTab1:updateUI()
    if G_checkCanRrefreshAfterRequest(self,{layerType="CCLayer"}) == false then
        return
    end
    -- --刷新窃取道具
    self:refreshProNum()

    self:refreshBtnState()
end

--点击跳过
function acQbqqTab1:clickMaskFunc()
    if self.isJumpAni then
        return 
    end
    self.isJumpAni = true
    self:setMaskLayer(false)
    self.autoEffIndex = 1
    self.isAuto = false
    self.autoIndex = 1
    self.autoList = {}
    self:refreshTopProNode()
    self:refreshMidNode()
    self:updateUI()
end

function acQbqqTab1:setMaskLayer(able)
    self.maskLayer:setVisible(able)
    if able then
        self.maskLayer:setPosition(ccp(0,0))
    else
        self.isJumpAni = false
        self.maskLayer:setPosition(ccp(9999,0))
    end
end

function acQbqqTab1:refreshProNum()
    self.proNum:setString(acQbqqVoApi:getProNum(self.costData.key))
    local buyLimit = acQbqqVoApi:getAcCfg("buyLimit")
    self.buyBtn:setVisible(buyLimit - self.vo.bl > 0)
end

function acQbqqTab1:refreshBtnState()
    local isBegin = acQbqqVoApi:isBegin() or self.isAuto
    for k, v in pairs(self.btnArr) do
        v.btn:setVisible(not isBegin)
    end
end

function acQbqqTab1:initTopProNode()
    if self.topNodeLayer and  G_isNull(self.topNodeLayer) == false then
        self.topNodeLayer:removeFromParentAndCleanup(true)
        self.topNodeLayer = nil
    end
    self.topNodeLayer = CCLayer:create()
    self.topNodeLayer:setAnchorPoint(ccp(0,0))
    self.topNodeLayer:setPosition(0, 0)
    self.bgLayer:addChild(self.topNodeLayer)

    local topBg = G_addSp(self.topNodeLayer,ccp(G_SW /2,G_SH - 192),"ac_qbqq_rd_fl.png",{anchorCcp = ccp(0.5,1)})
    self.topBg = topBg

    local rewardList = acQbqqVoApi:getAcCfg("rewardList")
    
    local iscale = 0.35
    local mw = 110 * iscale
    local mh = 137 * iscale
    for k, v in pairs(rewardList) do
        self.rdNodeList[k] = {}
        for i = 1, 3 do
            local x = 65 + mw / 2 + (i - 1) * (mw + 30)
            local y = 25 + mh / 2  + (k - 1) * (mh + 6)
            local img = G_addSp(topBg,ccp(x,y),"ac_qbqq_qb" .. v.quality .. ".png",{scale = iscale,anchorCcp = ccp(0.5,0.5)})
            local mask = G_addScale9Sp(img, getCenterPoint(img), "BlackBg.png", CCRect(2, 2, 2, 2),CCSizeMake(110,137), {anchorCcp = Anchor.MiddleCenter, opacity = 0.4 * 255,touchNum=1})
            self.rdNodeList[k]["node" ..i] = img
            self.rdNodeList[k]["mask" ..i] = mask
        end
        local lby = 49 +  (k - 1) * (18 + 33)
        local rdy = 47 +  (k - 1) * (40 + 12)
        local qb_lb = G_addWrapLb(topBg, ccp(274,lby),getlocal("ac_qbqq_qb_tips" .. k), G_getLS(18,16),145, {fColor = ccc3(46,54,74),anchorCcp=ccp(0,0.5), lbType="left"})
        local arraw = G_addSp(topBg,ccp(440,lby),"ac_qbqq_jt.png",{anchorCcp = ccp(0,0.5)})
        local rd = FormatItem(v.reward,nil,true)[1]
        local ricon= G_addItem(topBg,self.layerNum +1,ccp(G_SW - 89,rdy),40,rd,{numSize = 16,isShowNum = true,callFun = nil,anchorCcp = ccp(1,0.5)})
        self.rdNodeList[k].ricon = ricon
        -- G_addOneEff(ricon,getCenterPoint(ricon),10,"ac_qbqq_eff_rdl_", {scale = 1 / ricon:getScale(),isOne = false,blendInfo={GL_SRC_ALPHA,GL_ONE},childNum = 3,anchorCcp=ccp(0.5,0.5)})
    end
    -- G_addOneEff(self.topBg,ccp(G_SW / 2,G_getPy(self.rdNodeList[1].node1)),10,'ac_qbqq_eff_zt_', {isOne = false,blendInfo={GL_SRC_ALPHA,GL_ONE},childNum = 3,anchorCcp=ccp(0.5,0.5)})
    self:refreshTopProNode()
end

--开始新的一轮
function acQbqqTab1:startNewRound()
    if self.isJumpAni then
        return 
    end

    if self.isAuto then
        self.autoRdNumArr = {[1] = 0,[2] = 0,[3] = 0}
    end

    self:refreshTopProNode()
    self:refreshMidNode()
    self:startCardAni()
    -- self:updateUI()
end

function acQbqqTab1:refreshTopProNode()
    for k, v in pairs(self.rdNodeList) do
        local num = acQbqqVoApi:getRdStateByQuality(k)
        if self.isAuto then
            num =  self.autoRdNumArr[k]
        end
        for i = 1,3 do
            v["mask" ..i]:setVisible(i > num)
        end
    end
end


function acQbqqTab1:initMidNode()
    if self.midNodeLayer and  G_isNull(self.midNodeLayer) == false then
        self.midNodeLayer:removeFromParentAndCleanup(true)
        self.midNodeLayer = nil
    end

    if self.showNodeLayer and  G_isNull(self.showNodeLayer) == false then
        self.showNodeLayer:removeFromParentAndCleanup(true)
        self.showNodeLayer = nil
    end

    self.midNodeLayer = CCLayer:create()
    self.midNodeLayer:setAnchorPoint(ccp(0,0))
    self.midNodeLayer:setPosition(0, 0)
    self.bgLayer:addChild(self.midNodeLayer)

    local qbClick = function(t1,t2,tag)
        if G_checkClickEnable()==false then
            do
                return
            end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        local isBegin = acQbqqVoApi:isBegin()
        if not isBegin then
            G_showTipsDialog(getlocal("ac_qbqq_begin_tips"))
            return
        end
        if self.vo.rl and self.vo.rl[tag] > 0 then
            G_showTipsDialog(getlocal("ac_qbqq_no_qb_tips"))
            return
        end
        local function callback(fn,data)
            local ret,sData = base:checkServerData(data)
            if ret == true then
                if sData.data then
                    if G_checkCanRrefreshAfterRequest(self,{layerType="CCLayer"})== true then
                        acQbqqVoApi:updateData(sData.data.qbqq)
                        if sData.data.reward then
                            FormatItem2(sData.data.reward, true, true)
                        end
                        self:turnCardAni(tag,self.vo.rl[tag])
                        self:updateUI()
                    end
                end
            end
        end
        socketHelper:qbqq_decipher(tag,callback)
    end
    -- {
    --     13,5,6,14,   1，2，3，4
    --     7,1,2,8,    5，6，7，8
    --     9,3,4,10,   9，10，11，12
    --     15,11,12,16. 13，14，15，16
    -- }
    local rlList = acQbqqVoApi:getRlData()
    local scale = G_isIPad(0.7,1)
    local mw,mh = 110 * scale,137 * scale
    local ofx,ofy = G_isIPad(138,79),425
    local midx,midy = 17,10
    for k, v in pairs(rlList) do
        local xk = (k - 1) % 4 + 1
        local yk = math.ceil(k / 4) 
        local x = ofx + mw / 2 + (xk - 1) * (mw + midx)
        local y = G_SH - ofy - mh / 2 - (yk - 1) * (mh + midy)
        local qbNode = G_addNode(self.midNodeLayer,ccp(x,y), {scale = scale,anchorCcp = ccp(0.5,0.5),size = CCSizeMake(110,137)})
        local qbIcon = G_addSp(qbNode,getCenterPoint(qbNode),"ac_qbqq_qb" .. v .. ".png",{tag = k,callFun = qbClick,layerNum = self.layerNum,scale = 1,anchorCcp = ccp(0.5,0.5)})
        local qb_lb = G_addWrapLb(qbNode, ccp(G_getCx(qbNode) - 4,G_getH(qbNode) - 31),getlocal("ac_qbqq_qb_quality" .. v), G_getLS(18,16),G_getW(qbNode), {anchorCcp=ccp(0.5,0.5), lbType="center"})
        qb_lb:setVisible(v > 0)
        self.qbNodeList[k] = {lb = qb_lb,pos = ccp(x,y),node = qbNode,icon = qbIcon}
    end
end

function acQbqqTab1:refreshMidNode()
    local rlList = acQbqqVoApi:getRlData(self.isAuto)
    -- if self.isAuto then
    --     rlList = {0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0}
    --     -- local data = self.autoList[self.autoIndex]
    --     -- for k, v in pairs(data) do
    --     --     rlList[v[1]] = v[2] 
    --     -- end
    -- end
    for k, v in pairs(self.qbNodeList) do
        self:refreshOneCard(k,rlList[k])
    end
end

function acQbqqTab1:refreshOneCard(idx,quality)
    local qbNode = self.qbNodeList[idx]
    if qbNode then
        qbNode.lb:setVisible(quality > 0)
        qbNode.lb:setString(getlocal("ac_qbqq_qb_quality" .. quality))
        G_changeSprite(qbNode.icon,"ac_qbqq_qb" .. quality .. ".png")
    end
end

-- function acQbqqTab1:startCardAni()
--     local moveFunc = function(node,time)
--         local move = CCMoveTo:create(time,ccp(G_SW /2,G_SH - 710))
--         node:runAction(move)
--     end
--     local arr1 = {1,4,13,16}
--     for k, v in pairs(arr1) do
--         moveFunc(self.qbNodeList[v].node,0.7)
--     end

--     G_DelayTime(self.bgLayer,function ()
--         local arr2 = {2,3,5,8,9,12,14,15}
--         for k, v in pairs(arr2) do
--             moveFunc(self.qbNodeList[v].node,0.5)
--         end
--     end,0.2)

--     G_DelayTime(self.bgLayer,function ()
--         local arr3 = {6,7,10,11}
--         for k, v in pairs(arr3) do
--             moveFunc(self.qbNodeList[v].node,0.3)
--         end
--     end,0.4)

--     G_DelayTime(self.bgLayer,function ()
--         self:zkCardAni()
--     end,1)
-- end

-- function acQbqqTab1:zkCardAni()
--     local moveFunc = function(node,time,pos)
--         local move = CCMoveTo:create(time,pos)
--         node:runAction(move)
--     end
--     local arr1 = {1,4,13,16}
--     for k, v in pairs(arr1) do
--         moveFunc(self.qbNodeList[v].node,0.7,self.qbNodeList[v].pos)
--     end

--     G_DelayTime(self.bgLayer,function ()
--         local arr2 = {2,3,5,8,9,12,14,15}
--         for k, v in pairs(arr2) do
--             moveFunc(self.qbNodeList[v].node,0.5,self.qbNodeList[v].pos)
--         end
--     end,0.2)

--     G_DelayTime(self.bgLayer,function ()
--         local arr3 = {6,7,10,11}
--         for k, v in pairs(arr3) do
--             moveFunc(self.qbNodeList[v].node,0.3,self.qbNodeList[v].pos)
--         end
--         if self.isAuto then
--             G_DelayTime(self.bgLayer,function ()
--                 local data = self.autoList[self.autoIndex]
--                 local rdata = data[self.autoEffIndex]
--                 self:turnCardAni(rdata[1],rdata[2])
--             end,0.5)
--         end
--     end,0.4)
-- end

function acQbqqTab1:playCardAnimation(animationType)
    -- 通用动画配置（收缩/展开共用）
    local config = {
        collapse = {
            groups = {
                {nodes = {1,4,13,16}, duration = 0.7, delay = 0},
                {nodes = {2,3,5,8,9,12,14,15}, duration = 0.5, delay = 0.2},
                {nodes = {6,7,10,11}, duration = 0.3, delay = 0.4}
            },
            getTargetPos = function() return ccp(G_SW/2, G_SH-710) end
        },
        expand = {
            groups = {
                {nodes = {1,4,13,16}, duration = 0.7, delay = 0},
                {nodes = {2,3,5,8,9,12,14,15}, duration = 0.5, delay = 0.2},
                {nodes = {6,7,10,11}, duration = 0.3, delay = 0.4, isFinal = true}
            },
            getTargetPos = function(_, idx) return self.qbNodeList[idx].pos end
        }
    }
    
    local animConfig = config[animationType]
    if not animConfig then return end

    local function processGroup(group)
        for _, idx in ipairs(group.nodes) do
            local node = self.qbNodeList[idx].node
            if node then
                local targetPos = animConfig.getTargetPos(self, idx)
                node:runAction(CCMoveTo:create(group.duration, targetPos))
            end
        end
        
        -- 展开动画的特殊处理
        if animationType == "expand" and group.isFinal and self.isAuto then
            G_DelayTime(self.bgLayer, function()
                local data = self.autoList[self.autoIndex]
                if data then
                    local rdata = data[self.autoEffIndex]
                    self:turnCardAni(rdata[1], rdata[2])
                end
            end, 0.5)
        end
    end

    -- 处理每个动画组（优化delay=0的情况）
    for _, group in ipairs(animConfig.groups) do
        if group.delay == 0 then
            processGroup(group) -- 立即执行
        else
            G_DelayTime(self.bgLayer, function()
                processGroup(group)
            end, group.delay)
        end
    end
    
    -- -- 执行动画组
    -- for _, group in ipairs(animConfig.groups) do
    --     G_DelayTime(self.bgLayer, function()
    --         for _, idx in ipairs(group.nodes) do
    --             local node = self.qbNodeList[idx].node
    --             if node then
    --                 local targetPos = animConfig.getTargetPos(self, idx)
    --                 node:runAction(CCMoveTo:create(group.duration, targetPos))
    --             end
    --         end
            
    --         -- 展开动画的特殊处理
    --         if animationType == "expand" and group.isFinal and self.isAuto then
    --             G_DelayTime(self.bgLayer, function()
    --                 local data = self.autoList[self.autoIndex]
    --                 local rdata = data[self.autoEffIndex]
    --                 self:turnCardAni(rdata[1], rdata[2])
    --             end, 0.5)
    --         end
    --     end, group.delay)
    -- end
end

function acQbqqTab1:startCardAni()
    self:playCardAnimation("collapse")
    G_DelayTime(self.bgLayer, function()
        self:zkCardAni()
    end, 1)
end

function acQbqqTab1:zkCardAni()
    self:playCardAnimation("expand")
end


function acQbqqTab1:turnCardAni(tag,quality)
    if self.isJumpAni then
        return 
    end
    local function deepBack()
        if self.isJumpAni then
            return 
        end
        self.autoEffIndex = self.autoEffIndex + 1
        local data = self.autoList[self.autoIndex]
        if self.autoEffIndex > SizeOfTable(data) then 
            self.autoEffIndex = 1
            self.autoIndex = self.autoIndex + 1
            if self.autoIndex > SizeOfTable(self.autoList) then
                self.isAuto = false
                self.autoIndex = 1
                self.autoList = {}
                self:updateUI()
                self:setMaskLayer(false)
            else
                self:startNewRound()
            end
        else
            local rdata = data[self.autoEffIndex]
            self:turnCardAni(rdata[1],rdata[2])
        end
    end

    local qbNode = self.qbNodeList[tag]
    local effArr = {[2] = "ac_qbqq_eff_djfpg_",[3] = "ac_qbqq_eff_gjfpg_"}
    local qbEffArr = {[1] = "ac_qbqq_eff_lslg_",[2] = "ac_qbqq_eff_zslg_",[3] = "ac_qbqq_eff_cslg_"}
    local rdEffArr = {[1] = "ac_qbqq_eff_rdl_",[2] = "ac_qbqq_eff_rdz_",[3] = "ac_qbqq_eff_rdc_"}

    if qbNode then
        self:refreshOneCard(tag,quality) --G_getCx(qbNode.node) - 4,G_getCy(qbNode.node) + 0.5
        G_addOneEff(qbNode.node, ccp(50,69),10, "ac_qbqq_eff_fp_", {isOne = true,blendInfo={GL_SRC_ALPHA, GL_ONE_MINUS_SRC_ALPHA},childNum = 3,anchorCcp=ccp(0.5,0.5)})
        if effArr[quality] then
            G_addOneEff(qbNode.node,ccp(50,69),10, effArr[quality], {delayTime1 = 0.5,isOne = true,blendInfo={GL_SRC_ALPHA,GL_ONE},childNum = 3,anchorCcp=ccp(0.5,0.5)})
        end
        local num = acQbqqVoApi:getRdStateByQuality(quality)
        if self.isAuto then
            self.autoRdNumArr[quality] = self.autoRdNumArr[quality] + 1
            num = self.autoRdNumArr[quality]
        end
        local rdnode = self.rdNodeList[quality]
        if rdnode then
            local icon = rdnode["node" ..num]
            local mask = rdnode["mask" ..num]
            local ricon = rdnode.ricon
            if icon and mask and ricon then
                -- mask:setVisible(false)
                local effback = function()
                    if num >= 3 then
                        G_addOneEff(self.topBg,ccp(G_SW / 2,G_getPy(icon)),10,'ac_qbqq_eff_zt_', {isOne = true,blendInfo={GL_SRC_ALPHA,GL_ONE},childNum = 3,anchorCcp=ccp(0.5,0.5)})
                        G_addOneEff(ricon,getCenterPoint(ricon),10,rdEffArr[num], {callBack = deepBack,scale = 1 / ricon:getScale(),isOne = true,blendInfo={GL_SRC_ALPHA,GL_ONE},childNum = 3,anchorCcp=ccp(0.5,0.5)})
                    else
                        deepBack()
                    end
                end
                G_DelayTime(mask,function ()
                    mask:setVisible(false)
                end,0.5)
                G_addOneEff(icon, getCenterPoint(icon),10, qbEffArr[quality], {callBack = effback,scale = 1/ 0.35,delayTime1 = 0.5,isOne = true,blendInfo={GL_SRC_ALPHA,GL_ONE},childNum = 3,anchorCcp=ccp(0.5,0.5)})
            end
        end
    end
end
function acQbqqTab1:initBottomNode()
    if self.bottomNodeLayer and  G_isNull(self.bottomNodeLayer) == false then
        self.bottomNodeLayer:removeFromParentAndCleanup(true)
        self.bottomNodeLayer = nil
    end

    if self.openBtn and  G_isNull(self.openBtn) == false then
        self.openBtn:removeFromParentAndCleanup(true)
        self.openBtn = nil
    end
   
    self.bottomNodeLayer = CCLayer:create()
    self.bottomNodeLayer:setAnchorPoint(ccp(0,0))
    self.bottomNodeLayer:setPosition(0, 0)
    self.bgLayer:addChild(self.bottomNodeLayer,1)

    local function getWay()
        self:buyItem()
    end

    local pbg = G_addSp(self.bottomNodeLayer,ccp(G_SW / 2,100),"cnd21_shop_numbg.png",{layerNum = self.layerNum,scale = 1,anchorCcp = ccp(0.5,0)})
    self.buyBtn = G_addBtn(pbg, self.layerNum, ccp(G_getW(pbg),G_getH(pbg) / 2), "", "cnd21_shop_plus.png", "cnd21_shop_plus.png", getWay, {anchorCcp=ccp(1,0.5), touchNum=8})
    local picon= G_addItem(pbg,self.layerNum +1,ccp(0,G_getH(pbg) / 2),30,self.costData,{isNoBg = true,isShowNum = false,callFun = nil,anchorCcp = ccp(0,0.5)})
    local proNum = G_addLb(pbg,getCenterPoint(pbg),"",20,{anchorCcp = ccp(0.5,0.5)})
    self.proNum = proNum

    local drawFunc = function(tag)
        if G_checkClickEnable()==false then
            do
                return
            end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end

        -- if not self.isClick then
        --     return 
        -- end

        local pnum = acQbqqVoApi:getProNum(self.costData.key)
        if pnum < self.costData.num then
            G_showTipsDialog(getlocal("ac_wxtm_lb3"))
            do return end
        end

        local idx = tag == 1 and 1 or 2
        if idx == 1 then
            local function callback(fn,data)
                local ret,sData = base:checkServerData(data)
                if ret == true then
                    if sData.data then
                        if G_checkCanRrefreshAfterRequest(self,{layerType="CCLayer"})== true then
                            acQbqqVoApi:updateData(sData.data.qbqq)
                            -- self:refreshTopProNode()
                            -- self:refreshMidNode()
                            -- self:startCardAni()
                            self:startNewRound()
                            self:updateUI()
                            
                        end
                    end
                end
            end
            socketHelper:qbqq_sdstart(callback)
        else
            self.isAuto = true
            self:setMaskLayer(true)
            local function callback(fn,data)
                local ret,sData = base:checkServerData(data)
                if ret == true then
                    if sData.data then
                        if G_checkCanRrefreshAfterRequest(self,{layerType="CCLayer"})== true then
                            acQbqqVoApi:updateData(sData.data.qbqq)
                            self.autoList = sData.data.qbqq.list
                            self:startNewRound()
                            if sData.data.reward then
                                FormatItem2(sData.data.reward, true, true)
                            end
                            self:updateUI()
                        end
                    end
                else
                    self.isAuto = false
                    self:setMaskLayer(false)
                end
            end
            socketHelper:qbqq_auto(callback)
        end
    end
    for i = 1,2 do
        local isOne = i == 1
        local num = isOne and 1 or 10
        local x = isOne and G_SW / 2 - 61 - 78 or G_SW / 2 + 61 + 78
        local bstr = isOne and "newUI_btn5.png" or "newUI_btn4.png"
        local oneBtn = G_addBtn(self.bottomNodeLayer, self.layerNum, ccp(x,42), getlocal("ac_qbqq_draw_btn" .. i), bstr, bstr, drawFunc, {tag = num,anchorCcp=ccp(0.5,0)})
        self.btnArr[i] = {btn= oneBtn}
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
                        require "luascript/script/game/scene/gamedialog/activityAndNote/acQbqqLogSD"
                        local td=acQbqqLogSD:new()
                        local params = {layerNum=self.layerNum + 1, parent=self, titleStr=getlocal("ac_lpbx_record_title"), width=530, height=650, logList=sData.data.log}
                        td:init(params)
                    end
                end
            end
        end
        socketHelper:qbqq_getlog(callback)
    end
    local recordBtn = G_addBtn(self.bottomNodeLayer,self.layerNum, ccp(G_SW- 26, 90),"","ac_qcbs_log.png","ac_qcbs_log.png",recordFunc,{anchorCcp=ccp(1,0), touchNum=7,childNum = 2})
end

function acQbqqTab1:dispose()
    G_rp("public/acQcbs/acQcbs")       --抽奖记录图标
    G_rp("public/acCND21/acCND21")     --购买窃取道具
    G_rj("public/acQbqq/ac_qbqq_bg.jpg")
    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer=nil
    end
end

function acQbqqTab1:buyItem()
    local buyLimit = acQbqqVoApi:getAcCfg("buyLimit")
    local onePrice = acQbqqVoApi:getAcCfg("buyCost")
    local maxNum
    local proNum = playerVoApi:getGems()
    local canNum = math.floor(proNum / onePrice)

    local function gotoPayHandler()
        G_goToDialog("gb", self.layerNum + 1, true)
    end
    
    if canNum == 0 then 
        smallDialog:showSureAndCancle("PanelHeaderPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),gotoPayHandler,getlocal("dialog_title_prompt"),getlocal("alliance_createAllianceNoGem"),nil,self.layerNum+1,nil,nil,nil,getlocal("confirm"),getlocal("cancel"))
        return 
    end

    if buyLimit then
        maxNum = buyLimit - self.vo.bl 
    else
        maxNum = canNum
    end
    maxNum = maxNum > canNum and canNum or maxNum
    if maxNum <= 0 then
        G_showTipsDialog(getlocal("noenough_prop1"))
        return 
    end
    local function confirmFunc(selectNum)
        local function callback(fn,data)
            local ret,sData=base:checkServerData(data)
            if ret==true and sData.data.qbqq then
                if G_checkCanRrefreshAfterRequest(self,{layerType="CCLayer"})== true then
                    acQbqqVoApi:updateData(sData.data.qbqq)
                    FormatItem2(sData.data.reward, true, true)
                    self:refreshProNum()
                end
            end
        end
        socketHelper:qbqq_buy(selectNum,callback)
    end
    local params = {} -- newSmall的基础参数
    params.layerNum = self.layerNum + 1
    params.titleStr = " "
    params.width = 540
    params.height = 500
    params.jpgBg = true

    params.dataTb = {} -- newSmall的特殊处理参数
    params.dataTb.selectCallBack = confirmFunc
    params.dataTb.item = self.costData
    params.dataTb.btn = { pic = "newUI_btn5.png", str = getlocal("buy")}
    params.dataTb.selectMax = maxNum
    params.dataTb.selectMin = params.dataTb.selectMax > 0 and 1 or params.dataTb.selectMax
    params.dataTb.costItem = { pic = "IconGold.png", num = onePrice, scale = 1}
    G_showSelectNumNewSD(params)
end

-- function acQbqqTab1:timeOutCallBack()
--     self.touchEnable=true
--     base:removeTimeOutEvent(self)
-- end
