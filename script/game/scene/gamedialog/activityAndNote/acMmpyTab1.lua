acMmpyTab1=commonDialog:new()

function acMmpyTab1:new()
    local nc={}
    setmetatable(nc, self)
    self.__index=self
    G_ap("public/acQsjc/acQsjc")
    G_ap("public/acFsjnl/acFsjnlImage1")  
    return nc
end 

function acMmpyTab1:dispose()
    G_rp("public/acQsjc/acQsjc") --购买道具的+号
    G_rp("public/acFsjnl/acFsjnlImage1")
    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer=nil
    end
end

function acMmpyTab1:init(layerNum,parent)
    self.bgLayer=CCLayer:create()
    self.layerNum=layerNum
    self.parent=parent
    self.qbNodeList = {}
    self.btnArr = {}
    self.isJumpAni = false  --是否跳过动画
    self.aniIndex = 1
    self.aniMaxIndex = 0
    self.gkPointList = {}
    self.recordReward = {}
    self.cReward = {}
    self.oldPointIndex = 0
    self:initTableView()
    return self.bgLayer
end

function acMmpyTab1:initTableView()
    G_addSp_noPlist(self.bgLayer, "public/acMmpy/ac_mmpy_main_bg.jpg", ccp(G_SW / 2,G_SH-84), {anchorCcp=ccp(0.5,1)})

    self.vo =  acMmpyVoApi:getAcVo()

    local timeTips=GetTTFLabel(getlocal("activity_timeLabel"),G_getLS(20,16))
    timeTips:setAnchorPoint(ccp(0.5,0.5))
    timeTips:setPosition(ccp(G_SW / 2,G_SH - 165))
    timeTips:setColor(G_ColorBlue)
    self.bgLayer:addChild(timeTips,4)

    local timeStr=activityVoApi:getActivityTimeStr(self.vo.st,self.vo.et - 86400)
    local timeLabel=GetTTFLabel(timeStr,G_getLS(20,16))
    timeLabel:setAnchorPoint(ccp(0.5,0.5))
    timeLabel:setPosition(ccp(G_SW / 2, G_SH - 185))
    self.bgLayer:addChild(timeLabel,4)
    self.timeLabel = timeLabel
    local tb = {paramTb = {},anchorCcp = ccp(1, 0.5)}
    G_addInfoBtn(self.bgLayer, self.layerNum, ccp(G_SW - 15, G_SH-175), 6, "ac_mmpy_info_v".. self.vo.appear .. "_des",tb)

    --道具
    self.vo = acMmpyVoApi:getAcVo()
    local drawProp = acMmpyVoApi:getAcCfg("drawProp")
    self.costData = FormatItem(drawProp,nil,true)[1]

    self.oldGkNum = self.vo.c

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

    local num,rcost = acMmpyVoApi:getGkRdNum()
    self.rdPLb = G_addLb(self.bgLayer,ccp(G_SW - 18,G_SH - 220+G_getLS(0, 5)),"x" .. num,18,{anchorCcp = ccp(1,0.5),fColor = ccc3(183,247,255)})
    local rdPic,scale,numLabel,iconBg= G_addItem(self.bgLayer,self.layerNum +1,ccp(G_getPx(self.rdPLb) - G_getW(self.rdPLb) - 5,G_getPy(self.rdPLb)),25,rcost,{anchorCcp = ccp(1,0.5)})
    -- iconBg:setOpacity(0)
    
    local rdTips = G_addWrapLb(self.bgLayer,ccp(G_getPx(rdPic) - G_getW(rdPic,true)-10,G_getPy(self.rdPLb)),getlocal("ac_mmpy_rewardTitle1"),18,500,{anchorCcp = ccp(1,0.5),lbType = "right"})

end

function acMmpyTab1:tick()
    if acMmpyVoApi:isToday()~=self.isToday then
        self.isToday=acMmpyVoApi:isToday()
        self:refreshProNum()
    end
end

function acMmpyTab1:updateUI(effect)
    if G_checkCanRrefreshAfterRequest(self,{layerType="CCLayer"}) == false then
        return
    end
    self.vo = acMmpyVoApi:getAcVo()
    -- -- --刷新破译道具
    self:refreshProNum()

    self:refreshBtnState()

    self.gkLb:setString(getlocal("ac_mmpy_gk_lb",{self.vo.c}))

    if self.vo.c ~= self.oldGkNum then
        self.oldGkNum = self.vo.c
        if effect == false then
            self:initGKPoint()
        else
            self:initGKPoint(true)
        end
    end
end

function acMmpyTab1:refreshTv()
    self.qbNodeList = {}
    if self.tv then
        self.tv:setContentSize(CCSizeMake(438,self:getTvHeight()))
        self.tv:reloadData()
        self.tv:recoverToRecordPoint(ccp(0,0))
    end
end
--点击跳过
function acMmpyTab1:clickMaskFunc()
    if self.isJumpAni then
        return 
    end
    self.vo = acMmpyVoApi:getAcVo()
    self.isJumpAni = true
    self:setMaskLayer(false)
    self.aniMaxIndex = 0
    self.aniIndex = 1
    self:initGKPoint()
    self:refreshTv()
    self:updateUI(false)
    self:showReward()
    if self.yh then
        self.yh:setScale(0)
    end
end

function acMmpyTab1:setMaskLayer(able)
    self.maskLayer:setVisible(able)
    if able then
        self.maskLayer:setPosition(ccp(0,0))
    else
        self.isJumpAni = false
        self.maskLayer:setPosition(ccp(9999,0))
    end
end

function acMmpyTab1:refreshProNum()
    self.proNum:setString(acMmpyVoApi:getProNum(self.costData.key))
    local buyLimit = acMmpyVoApi:getAcCfg("buyLimit")
    self.buyBtn:setVisible(buyLimit - acMmpyVoApi:getBNum() > 0)
end

function acMmpyTab1:refreshBtnState()
    local pnum = acMmpyVoApi:getProNum(self.costData.key)
    for k, v in pairs(self.btnArr) do
        local able = k == 1 and (pnum >= 1) or (pnum >= 10)
        v.btn:setEnabled(able)
    end
end


function acMmpyTab1:initMidNode()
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

    local gkd = G_addSp(self.midNodeLayer,ccp(G_SW /2,G_SH - 205),"ac_mmpy_gkd.png",{anchorCcp = ccp(0.5,1)})
    self.gkLb = G_addWrapLb(self.midNodeLayer, ccp(G_SW /2,G_SH - 231),"", G_getLS(22,20),G_SW, {fColor1 = ccc3(46,54,74),anchorCcp=ccp(0.5,0.5), lbType="center"})

   local tvH = 476 --self:getTvHeight() > 476 and 476 or self:getTvHeight()
    -- local tvH = 100
    local function callBack(...)
        return self:eventHandler(...)
    end
    local hd= LuaEventHandler:createHandler(callBack)
    self.tv=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(438,tvH),nil)
    -- self.tv:setTableViewTouchPriority(-(self.layerNum-1)*20-1)
    self.tv:setPosition(ccp(99,G_SH - 273 - 476))
    -- local recordPoint = self.tv:getRecordPoint()
    -- local x1,yq = recordPoint.x,recordPoint.y
    self.tv:recoverToRecordPoint(ccp(0,0))
    self.midNodeLayer:addChild(self.tv)
    -- G_addLayerColor(self.tv,ccp(0,0),{size = CCSizeMake(438,tvH),color = ccc3(255,0,0)})
end

function acMmpyTab1:eventHandler(handler,fn,idx,cel)
    if fn=="numberOfCellsInTableView" then
        return 1
    elseif fn=="tableCellSizeForIndex" then
        return CCSizeMake(438,self:getTvHeight())
    elseif fn=="tableCellAtIndex" then
        local cell=CCTableViewCell:new()
        cell:autorelease()
        self:initMMNode(cell)
        return cell
    elseif fn=="ccTouchBegan" then
        return true
    elseif fn=="ccTouchMoved" then
    elseif fn=="ccTouchEnded"  then
    end
end

function acMmpyTab1:getTvHeight()
    local size = SizeOfTable(self.vo.info)
    return (76 * size) + ((size - 1) * 4)
end

function acMmpyTab1:initMMNode(parent)
    -- G_addLayerColor(parent,ccp(0,0),{size = CCSizeMake(438,self:getTvHeight()),color = ccc3(255,0,0)})
    local info = self.vo.info or {}
    for k, v in pairs(info) do
        local y = (k - 1) * (76 + 4)
        local qbNode = G_addNode(parent,ccp(0,y), {anchorCcp = ccp(0,0),size = CCSizeMake(438,76)})
        local qbIcon = G_addSp(qbNode,getCenterPoint(qbNode),"ac_mmpy_mbg_" .. v[1] .. ".png",{tag = k,callFun = nil,layerNum = self.layerNum,scale = 1,anchorCcp = ccp(0.5,0.5)})
        local rd = FormatItem(v[3],nil,true)
        local posXTb = G_getIconSequencePosx(2, 30,G_getW(qbNode) / 2,SizeOfTable(rd))
        for k,v in pairs(rd) do
            G_addItem(qbNode, self.layerNum, ccp(posXTb[k],G_getH(qbNode) / 2), 50, v, {anchorCcp=ccp(0.5,0.5),touchNum=6,isShowNum=true})
        end
        self.qbNodeList[k] = {node = qbNode}
    end
end

function acMmpyTab1:initBottomNode()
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

    local ry = G_isIPad(203,379)

    local function getWay()
        self:buyItem()
    end

    local pbg = G_addSp(self.bottomNodeLayer,ccp(G_SW / 2,ry - 94),"ac_mmpy_numbg.png",{anchorCcp = ccp(0.5,1)})
    self.buyBtn = G_addBtn(pbg, self.layerNum, ccp(G_getW(pbg),G_getH(pbg) / 2), "", "ac_common_plus.png", "ac_common_plus.png", getWay, {anchorCcp=ccp(1,0.5), touchNum=8, scale=0.5})
    local picon= G_addItem(pbg,self.layerNum +1,ccp(0,G_getH(pbg) / 2),50,self.costData,{isNoBg = true,isShowNum = false,callFun = nil,anchorCcp = ccp(0,0.5)})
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
        -- self:randomNumAni(5)
        -- if true then
        --     return
        -- end
        local pnum = acMmpyVoApi:getProNum(self.costData.key)
        if pnum < self.costData.num then
            G_showTipsDialog(getlocal("activity_fyss_propNoEnough"))
            do return end
        end

        local idx = tag == 1 and 1 or 10
        local function callback(fn,data)
            local ret,sData = base:checkServerData(data)
            if ret == true then
                if sData.data then
                    if G_checkCanRrefreshAfterRequest(self,{layerType="CCLayer"})== true then
                        acMmpyVoApi:updateData(sData.data.mmpy)
                        self.recordReward = G_clone(sData.data.reward)
                        if sData.data.creward then
                            self.cReward = G_clone(sData.data.creward)
                        end
                        if tag == 1 then
                            self.aniMaxIndex = SizeOfTable(sData.data.reward)
                            self:setMaskLayer(true)
                            self:randomNumAni(self.aniMaxIndex)
                        else
                            self:showReward()
                            self:updateUI()
                            self:refreshTv()
                            self:initGKPoint()
                        end
                    end
                end
            else
                self:setMaskLayer(false)
            end
        end
        socketHelper:mmpy_draw(idx,callback)
    end

    local btnScale = 1
    for i = 1,2 do
        local isOne = i == 1
        local num = isOne and 1 or 10
        local x = isOne and G_SW / 2 - 35 - 105 or G_SW / 2 + 35 + 105
        local bstr = isOne and "ac_mmpy_btn_ten.png" or "ac_mmpy_btn_one.png"
        local oneBtn,bnu,blb = G_addBtn(self.bottomNodeLayer, self.layerNum, ccp(x,ry - 129), getlocal("ac_mmpy_logTitle",{num}), bstr, bstr, drawFunc, {fsize=G_getLS(20, 18)/btnScale,scale = btnScale,tag = num,anchorCcp=ccp(0.5,1)})
        blb:setPositionY(blb:getPositionY() + 20)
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
                local function showNoRecord()
                    smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("activity_huoxianmingjiang_log_tip0"),30)
                end
                local log = sData.data.log
                if log==nil or log[1]==nil then
                    showNoRecord()
                    do return end
                end

                local record={}
                for k,v in pairs(log) do
                    local color = {G_ColorWhite}
                    local titleS = getlocal("ac_mmpy_logTitle",{v[1]})
                    local rdTb = FormatItem(v[2], true, true)

                    table.insert(record,{award=rdTb,desc=titleS,time=v[3],colorTb=color})
                end
                -- local function sortFunc(a,b)
                --     if a and b and a.time and b.time then
                --         return tonumber(a.time)>tonumber(b.time)
                --     end
                -- end
                -- table.sort(record,sortFunc)
                local function confirmHandler()
                end
                require "luascript/script/game/scene/gamedialog/activityAndNote/acMingjiangpeiyangSmallDialog"
                acMingjiangpeiyangSmallDialog:showRewardsRecordDialog("TankInforPanel.png",CCSizeMake(550,G_VisibleSizeHeight-300),CCRect(130, 50, 1, 1),getlocal("activity_customLottery_RewardRecode"),record,false,self.layerNum+1,confirmHandler,true,20)
            
            end
        end
        socketHelper:mmpy_getlog(callback)
    end
    local recordBtn = G_addBtn(self.bottomNodeLayer,self.layerNum, ccp(G_SW- 6, ry),"","ac_common_img2.png","ac_common_img2.png",recordFunc,{anchorCcp=ccp(1,0), touchNum=7,childNum = 2})


    local function tqFunc()
        if G_checkClickEnable()==false then
            do
                return
            end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        --购买特权
        acMmpyVoApi:showGiftSD(self.layerNum,self)
    end
    local tqBtn = G_addBtn(self.bottomNodeLayer,self.layerNum, ccp(4, ry),"","ac_mmpy_btn_tq.png","ac_mmpy_btn_tq.png",tqFunc,{anchorCcp=ccp(0,0), touchNum=7,childNum = 2})
    
    local jdd = G_addSp(self.bottomNodeLayer,ccp(G_SW /2,ry - 23),"ac_mmpy_jdd.png",{anchorCcp = ccp(0.5,1)})
    self.jdd = jdd
    self:initGKPoint()
end

function acMmpyTab1:initGKPoint(effect)
    if self.jdd then
        self.jdd:removeAllChildrenWithCleanup(true)
    end
    local len = self.vo.t
    self.gkPointList = {}
    -- local d = n or 0    --处理跳关动画多出来的
    local rlList = acMmpyVoApi:getRlData()  
    local size = len - SizeOfTable(rlList)
    local posXTb = G_getIconSequencePosx(2, 21, G_SW/2,len)
    for i = 1, len, 1 do
        local img = "ac_mmpy_point1.png"
        if i <= size then
            img = "ac_mmpy_point2.png"
        elseif i == size + 1 then
            img = "ac_mmpy_point3.png"
            self.oldPointIndex = i
        end
        local sp = G_addSp(self.jdd,ccp(posXTb[i],G_getCy(self.jdd)),img,{anchorCcp = ccp(0.5,0.5)})
        self.gkPointList[i] = {sp = sp}
    end

    local num,rcost = acMmpyVoApi:getGkRdNum()
    if self.rdPLb then
        self.rdPLb:setString("x".. num)
    end
    if effect then
        local eff = G_addOneEff(self.bgLayer, ccp(G_SW / 2,G_SH / 2), 10, "ac_mmpy_chgk_eff", {childNum = 10,delay = 0.1, anchorCcp=ccp(0.5,0.5), isOne=true, blendInfo={GL_SRC_ALPHA, GL_ONE}})
    end
end

-- function acMmpyTab1:refreshGKPoint()
--     local len = self.vo.t
--     local rlList = acMmpyVoApi:getRlData()
--     local size = len - SizeOfTable(rlList)
--     local posXTb = G_getIconSequencePosx(2, 21, G_SW/2,len)
--     for i = 1, len, 1 do
--         local img = "ac_mmpy_point1.png"
--         if i <= size then
--             img = "ac_mmpy_point2.png"
--         elseif i == size + 1 then
--             img = "ac_mmpy_point3.png"
--         end
--         if self.gkPointList[i] then
--             G_changeSprite(self.gkPointList[i].sp,img)
--         end
--     end
-- end

function acMmpyTab1:refreshGKPointByNum()
    local len = self.vo.t
    local rlList = acMmpyVoApi:getRlData()
    local size = SizeOfTable(rlList)
    local posXTb = G_getIconSequencePosx(2, 21, G_SW/2,len)
    local idx = len - size 
    if self.gkPointList[self.oldPointIndex] then
        local sp = self.gkPointList[self.oldPointIndex].sp
        local back = function()
            G_changeSprite(self.gkPointList[self.oldPointIndex].sp,"ac_mmpy_point2.png")
            self.oldPointIndex = self.oldPointIndex + 1
            if self.gkPointList[self.oldPointIndex] then
                G_changeSprite(self.gkPointList[self.oldPointIndex].sp,"ac_mmpy_point3.png")
            end
        end
        local eff = G_addOneEff(sp, ccp(G_getW(sp)*0.5, G_getH(sp)*0.5), 10, "ac_mmpy_dl_eff", {delay = 0.07,callBack = back,scale = 0.5,anchorCcp=ccp(0.5,0.5), isOne=true, blendInfo={GL_SRC_ALPHA, GL_ONE}})
    end
end

function acMmpyTab1:showNodeAni(able)
    if self.aniMaxIndex == 0 then
        return
    end
    if self.aniIndex > self.aniMaxIndex then
        return
    end

    if not able then
        local curGk = self.recordReward[self.aniIndex][1]
        if curGk ~= self.oldGkNum then      --奖励跳关了
            self.oldGkNum = curGk
            self.vo = acMmpyVoApi:getAcVo()
            local n = self.vo.t - SizeOfTable(self.vo.info)  --处理跳关的动画数据
            if n > 0 then
                local idx = 1
                local len = SizeOfTable(self.recordReward)
                local start = math.max(1, len - n + 1)  -- 计算起始位置
                for i = start, len do  -- 正向遍历保证顺序
                    local temp = G_clone(self.recordReward[i])
                    local temp1 = {
                        [1] = temp[2],
                        [2] = "effSign",        --播放完要移除
                        [3] = temp[3]
                    }
                    table.insert(self.vo.info,idx,temp1)
                    idx = idx + 1
                end
                self:refreshTv()
                self.aniIndex = 1
                self.aniMaxIndex = n
                self:initGKPoint(true)
                G_DelayTime(self.bgLayer,function()
                    self:showNodeAni(true)
                end,1.1)
            end
            return
        end
    end

    local node = self.qbNodeList[self.aniIndex].node
    if not node then
        return
    end

    if SizeOfTable(self.recordReward) == 0 then
        return
    end
    
    local pnode = node:getParent()
    local eff = G_addOneEff(node, ccp(G_getW(node)*0.5, G_getH(node)*0.5), 10, "ac_mmpy_pl_eff", {delay = 0.1, anchorCcp=ccp(0.5,0.5), isOne=true, blendInfo={GL_SRC_ALPHA, GL_ONE}})

    -- local moveby=CCEaseOut:create(CCMoveBy:create(1.5,ccp(0,-80)),3)
    local delay = CCDelayTime:create(0.5)
    local back = CCCallFunc:create(function()
        node:setVisible(false)
    end)
    local moveby=CCMoveBy:create(0.5,ccp(0,-80))
    local call = CCCallFunc:create(function()
            local temp = self.vo.info[self.aniIndex]
            if temp and temp[2] == "effSign" then
                table.remove(self.vo.info,self.aniIndex)
            end
            self:refreshGKPointByNum()
            self.qbNodeList[self.aniIndex].node:setVisible(false)
            self.aniIndex = self.aniIndex + 1
            if self.aniIndex > self.aniMaxIndex then
                self.aniIndex = 1
                self.aniMaxIndex = 0
                self:updateUI()
                self:refreshTv()
                self:setMaskLayer(false)
                self:showReward()
                return 
            else
                self:showNodeAni()
            end
        -- end
    end)
    local seq = G_getActionSequence({delay,back,moveby,call})
    pnode:runAction(seq)
end

function acMmpyTab1:showReward()
    local temp = {}
    if SizeOfTable(self.recordReward) > 0 then
        for k, v in pairs(self.recordReward) do
            if v[3] then
                temp[k] = v[3]
            end
        end
    end
    if SizeOfTable(self.cReward) > 0 then
        table.insert(temp,self.cReward)
    end
    FormatItem2(temp, true, true)	
    self.cReward = {}
    self.recordReward = {}
end

function acMmpyTab1:randomNumAni(num)
    if not self.yh then
        self.yh = G_addSp(self.bgLayer,ccp(G_SW / 2,G_SH / 2),"ac_mmpy_yh_fl.png",{anchorCcp = ccp(0.5,0.5)})
        self.yhg = G_addSp(self.yh,getCenterPoint(self.yh),"ac_mmpy_yh_eff1.png",{anchorCcp = ccp(0.5,0.5)})
        self.numSp = G_addSp(self.yh,ccp(G_getCx(self.yh) + 3,G_getCy(self.yh) - 11),"ac_mmpy_eff_num1.png",{anchorCcp = ccp(0.5,0.5)})
    end
   
    --num 动画 从0-0.1秒 缩放从0 到1.5 0.1到0.2秒从1.5到1 然后消失 随机下一个数字 再执行这个动作
    self.yh:setScale(0)
    self.numSp:setScale(0)
    local randomCount = 0  -- 新增随机次数计数器
    local hitFirst = false -- 标记是否首次命中

    local function playNumAnimation()
        randomCount = randomCount + 1  -- 计数器放在函数开始处
        local randomNum = math.random(1,5) -- 生成1-5随机数
        G_changeSprite(self.numSp,"ac_mmpy_eff_num"..randomNum..".png")

        if randomCount == 1 and randomNum == num then
            hitFirst = true
        end
        local shouldStop = (hitFirst and randomCount >=3) or (not hitFirst and randomNum == num)

        local scaleUp = CCScaleTo:create(0.1, 1.5)   -- 0.1秒放大到1.5倍
        local scaleDown = CCScaleTo:create(0.1, 1.0)  -- 0.1秒缩小到1倍
        local fadeOut = CCFadeOut:create(0.1)         -- 0.1秒淡出
        local reset = CCCallFunc:create(function()
            self.numSp:setOpacity(255) -- 重置透明度
            if shouldStop then
                self.numSp:setScale(1)
                G_changeSprite(self.numSp,"ac_mmpy_eff_num"..num..".png")
                G_DelayTime(self.bgLayer,function()
                    if self.yh then
                        self.yh:setScale(0)
                    end
                    self:showNodeAni()
                end,0.3)
            else
                self.numSp:setScale(0) -- 重置缩放
                playNumAnimation()
            end
        end)
        
        local seq = G_getActionSequence({
            G_getActionSpawn({scaleUp, CCFadeIn:create(0.1)}), -- 同时执行放大和淡入
            scaleDown, 
            fadeOut,
            reset,
        })
        self.numSp:runAction(seq)
    end

    local scale = CCScaleTo:create(0.3, 1)   -- 0.1秒放大到1.5倍
    local callback = CCCallFunc:create(function()
        local action1 = G_getImageSequenceAnimate("ac_mmpy_yh_eff",1,10,0.17)
        local seq = G_getActionSequence({action1})
        self.yhg:runAction(CCRepeatForever:create(seq))
        playNumAnimation()
    end)
    self.yh:runAction(G_getActionSequence({scale,callback}))
end

function acMmpyTab1:buyItem()
    local buyLimit = acMmpyVoApi:getAcCfg("buyLimit")
    local onePrice = acMmpyVoApi:getAcCfg("buyCost")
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
        maxNum = buyLimit - acMmpyVoApi:getBNum() 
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
            if ret==true and sData.data.mmpy then
                if G_checkCanRrefreshAfterRequest(self,{layerType="CCLayer"})== true then
                    acMmpyVoApi:updateData(sData.data.mmpy)
                    FormatItem2(sData.data.reward, true, true)
                    playerVoApi:setGems(playerVoApi:getGems() - selectNum * onePrice)
                    self:refreshProNum()
                    self:refreshBtnState()
                end
            end
        end
        socketHelper:mmpy_buy(selectNum,callback)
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
    params.dataTb.costItem = FormatItem({u={{gem=onePrice,index=1}}})[1]
    params.dataTb.costItem.scale=0.4
    G_showSelectNumNewSD(params)
end

