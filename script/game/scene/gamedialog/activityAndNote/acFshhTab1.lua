acFshhTab1=commonDialog:new()

function acFshhTab1:new()
    local nc={}
    setmetatable(nc, self)
    self.__index=self
    return nc
end 

function acFshhTab1:init(layerNum,parent)
    self.bgLayer=CCLayer:create()
    self.layerNum=layerNum
    self.parent=parent
    self.proSize = 80           --攻击道具尺寸
    self.shipList = {}
    self.attackProInfo = {}
    self.attackProList = {}
    self.isShowResult = false   --结算面板是否弹过
    self.shipSize = {w = 264,h = 154}
    self.isBegin = acFshhVoApi:isBegin()
    self:initTableView()

    return self.bgLayer
end

function acFshhTab1:initTableView()
    self.vo = acFshhVoApi:getAcVo()
    self.markKey = "ac_fshh" .. self.vo.et
    self:initTopProNode()
    self:initMidShipNode()
    self:initBottomNode()
    -- 排名奖励预览
    local function showRFunc()
        if G_checkClickEnable()==false then
            do
                return
            end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)

     
        require "luascript/script/game/scene/gamedialog/activityAndNote/acFshhRewardSD"
        local td = acFshhRewardSD:new()
        local initData = {
            layerNum = self.layerNum + 10,
            titleStr = getlocal("ac_ryml_tab1"),
            noTouch = true,
            dataTb = {
                reward = acFshhVoApi:getPreRewardData(),
                titleStrTab = {getlocal("ac_fshh_lp_title1_v" .. acFshhVoApi:getTextVer()),getlocal("ac_fshh_lp_title2_v" .. acFshhVoApi:getTextVer()),getlocal("ac_fshh_lp_title3_v" .. acFshhVoApi:getTextVer())},
            }
        }
        td:init(initData)
    end
    local btnPreview = G_addBtn(self.bgLayer, self.layerNum, ccp(37,G_SH - 365), nil, "adj_icon_rewardPreview.png", "adj_icon_rewardPreview.png", showRFunc, {anchorCcp=ccp(0.5, 0.5), childNum=5, touchNum=7})

    local touchDialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackBg.png",CCRect(2,2,2,2),function()end)
    touchDialogBg:setTouchPriority(-(self.layerNum-1)*20-20)
    local rect=CCSizeMake(G_SW,G_VisibleSizeHeight-205)
    touchDialogBg:setContentSize(rect)
    touchDialogBg:setOpacity(200)
    touchDialogBg:setAnchorPoint(ccp(0,0))
    touchDialogBg:setPosition(ccp(9999,0))
    self.bgLayer:addChild(touchDialogBg,20)
    self.touchDialogBg=touchDialogBg
    local maskLb=GetTTFLabel(getlocal("activity_over"),30)
    maskLb:setAnchorPoint(ccp(0.5, 0.5))
    maskLb:setColor(G_ColorRed)
    maskLb:setPosition(ccp(touchDialogBg:getContentSize().width*0.5,touchDialogBg:getContentSize().height*0.5))
    touchDialogBg:addChild(maskLb)
    self:setMask()
end

function acFshhTab1:tick()
    self:setMask()
end

function acFshhTab1:setMask()
    if acFshhVoApi:acIsStop()==true then
        self.touchDialogBg:setVisible(true)
        self.touchDialogBg:setPosition(ccp(0,0))
    else
        self.touchDialogBg:setVisible(false)
        self.touchDialogBg:setPosition(ccp(9999,0))
    end
end


function acFshhTab1:updateUI()
    if G_checkCanRrefreshAfterRequest(self,{layerType="CCLayer"}) == false then
        return
    end
    local isFree = acFshhVoApi:isFree()
    self.isBegin = acFshhVoApi:isBegin()
    self.openBtn:setVisible(not self.isBegin and acFshhVoApi:acIsStop()==false) 
    self.bottomNodeLayer:setVisible(self.isBegin)
    self.tf:setVisible(self.isBegin)
    if self.isBegin then
        self.TouchNodeLayer:setTouchEnabled(true)
        self.bottomNodeLayer:setPositionX(0)
        self.openBtn:setPositionX(99999)
    else
        self.TouchNodeLayer:setTouchEnabled(false)
        self.bottomNodeLayer:setPositionX(99999)
        self.openBtn:setPositionX(0)
    end
    self.openProNode:setVisible(not isFree)

    local str = isFree and getlocal("daily_lotto_tip_2") or getlocal("ac_fshh_open_lb")
    tolua.cast(self.openBtn:getChildByTag(99),"CCLabelTTF"):setString(getlocal(str))
   
    --刷新船状态
    local shipCfg = acFshhVoApi:getShipCfg()
    local attackType = acFshhVoApi:getAcCfg("attackType")

    if SizeOfTable(self.shipList) > 0 and SizeOfTable(acFshhVoApi:getShipData()) > 0 then
        for key, value in pairs(self.shipList) do
            local type = acFshhVoApi:getShipData()[key][3] or 0
            local state = acFshhVoApi:getShipState(key)
            local shipImg = "ac_fshh_mask" .. type .. ".png"
            local iconImg = shipCfg[key].hp == 200 and "ac_fshh_ship2.png" or "ac_fshh_ship1.png"
            local tzImag = "ac_fshh_tz_" .. shipCfg[key].shipType .. ".png"
            G_changeSprite(value.shipTz,tzImag)
            G_changeSprite(value.shipMask,shipImg)
            G_changeSprite(value.shipIcon,iconImg)
            if attackType == 1 then --攻击
                value.eff_zh:setVisible(state == 2)
            else
                value.eff_a4:setVisible(state == 2)
            end
            value.scoreNode:setVisible(state == 3)
            if state == 3 then
                value.shipMask:setVisible(false)
            end
        end
    end

    self:refreshTopProNode()

    --观察道具
    self:refreshFindProNum()
    
    --刷新攻击道具
    self:refreshProNum()

    self:refreshOpenProNum()
end

function acFshhTab1:refreshProNum()
     --刷新攻击道具
     for index, value in pairs(self.attackProList) do
        local key = self.attackProInfo[index].key
        if key ~= "a7" then
            local num = acFshhVoApi:getProNum(key)
            value.proNum:setString("x" ..num)
        end
    end
end

function acFshhTab1:refreshOpenProNum()
    local a1Num = acFshhVoApi:getProNum("a1")
    local drawPropCfg = acFshhVoApi:getAcCfg("drawProp")
    local drawProp = FormatItem(drawPropCfg,nil,true)[1]
    self.openProNum:setString(a1Num .. "/" ..  drawProp.num)

    local isGet = acFshhVoApi:isGetChargeReward()
    self.flickEff:setVisible(isGet)

    local chargeReward = acFshhVoApi:getChargeRewardData()
    local rd = FormatItem(chargeReward,nil,true)[1]
    self.rLabel:setString("x" .. rd.num)
end

function acFshhTab1:refreshTopProNode()
    local isFrist = acFshhVoApi:isFristCharge()
    self.upSp:setVisible(isFrist)
    self.tf_tips:setVisible(isFrist)
    local chargeGem = acFshhVoApi:getAcCfg("chargeGem")
    local num = self.vo.c - self.vo.n * chargeGem
    self.cz_lb:setString(getlocal("ac_fshh_cz_lb",{num or 0,chargeGem}))
    self.timerSprite:setPercentage(num / chargeGem * 100)
end

function acFshhTab1:initTopProNode()
    if self.topNodeLayer and  G_isNull(self.topNodeLayer) == false then
        self.topNodeLayer:removeFromParentAndCleanup(true)
        self.topNodeLayer = nil
    end
    self.topNodeLayer = CCLayer:create()
    self.topNodeLayer:setAnchorPoint(ccp(0,0))
    self.topNodeLayer:setPosition(0, 0)
    self.bgLayer:addChild(self.topNodeLayer)
    local chargeGem = acFshhVoApi:getAcCfg("chargeGem")
    local pf = G_addSp(self.topNodeLayer,ccp(G_SW /2,G_SH - 208),"ac_fshh_pfo_f.png",{anchorCcp = ccp(0.5,1)})
    local cz_lb = G_addWrapLb(self.topNodeLayer, ccp(40,G_SH - 233), "", G_getLS(20,18),G_SW - 40, {anchorCcp=ccp(0, 0.5), lbType="left"})
    local cz_tips = G_addWrapLb(self.topNodeLayer, ccp(40,G_SH - 287),getlocal("ac_fshh_cz_tips",{chargeGem}), G_getLS(18,16),G_SW, {fColor = ccc3(216,124,93),anchorCcp=ccp(0,0.5), lbType="left"})
    self.cz_lb = cz_lb
   
    local chargeReward = acFshhVoApi:getChargeRewardData()
    -- local function preFunc()
    --     local ln = 4
    --     local isFrist = acFshhVoApi:isFristCharge()
    --     local isGet = acFshhVoApi:isGetChargeReward()
    --     local size1 = SizeOfTable(FormatItem(chargeReward,nil,true)) 
    --     local th = math.ceil(size1 / ln) * 130  + 150
    --     local str = isFrist and getlocal("ac_fshh_rewatd_tips1") or getlocal("ac_fshh_rewatd_tips2")
    --     local ptb = {
    --         showProNum = true,
    --         okBtnStr = getlocal("confirm"),
    --         okFunc = function ()

    --         end
    --     }
    --     if isGet then
    --         ptb.okBtnStr = getlocal("superEquipLimit_tab1_drawBtn")
    --         ptb.okFunc = function ()
    --             local function callback(fn,data)
    --                 local ret,sData=base:checkServerData(data)
    --                 if ret==true and sData.data.fshh then
    --                     if G_checkCanRrefreshAfterRequest(self,{layerType="CCLayer"})== true then
    --                         acFshhVoApi:updateData(sData.data.fshh)
    --                         FormatItem2(sData.data.fshh.reward, true, true)
    --                         self:refreshTopProNode()
    --                         self.parent:refreshRedPoint()
    --                     end
    --                 end
    --             end
    --             socketHelper:fshh_recharge(callback)
    --         end
    --     end
    --     G_showReward5(self.layerNum+1, CCSizeMake(540, th), str,chargeReward,getlocal("ac_jjhd_award"), ln ,ptb)
    -- end
    --进度奖励预览
    local function rdFunc()
        local isGet = acFshhVoApi:isGetChargeReward()
        if isGet then
            local function callback(fn,data)
                local ret,sData=base:checkServerData(data)
                if ret==true and sData.data.fshh then
                    if G_checkCanRrefreshAfterRequest(self,{layerType="CCLayer"})== true then
                        acFshhVoApi:updateData(sData.data.fshh)
                        FormatItem2(sData.data.fshh.reward, true, true)
                        self:refreshTopProNode()
                        self:refreshOpenProNum()
                        self.parent:refreshRedPoint()
                    end
                end
            end
            socketHelper:fshh_recharge(callback)
            return false
        else
            return true
        end
    end
    local attackType = acFshhVoApi:getAcCfg("attackType")
    local rd = FormatItem(chargeReward,nil,true)[1]
    local reward_pre,m,rLabel = G_addItem(self.topNodeLayer,self.layerNum +1,ccp(G_SW - 115,G_SH - 262),80,rd,{isShowNum = true,callFun = rdFunc,anchorCcp = ccp(0,0.5)})
    -- local reward_pre = G_addSp(self.topNodeLayer,ccp(G_SW - 120,G_SH - 265),"ac_fshh_jlyl.png",{callFun = preFunc,anchorCcp = ccp(0,0.5),layerNum = self.layerNum + 1})
    local tf = G_addSp(self.topNodeLayer,ccp(G_SW /2,G_SH - 325),"ac_fshh_wz_f.png",{anchorCcp = ccp(0.5,0.5)})
    local str = "ac_fshh_cz_tips2_v" .. acFshhVoApi:getTextVer()
    local t_tips = G_addWrapLb(tf, ccp(G_getW(tf) / 2,G_getH(tf) / 2),getlocal(str), G_getLS(20,18),G_SW, {anchorCcp=ccp(0.5,0.5), lbType="center"})
    self.tf = tf
    self.rLabel = rLabel
    --  --宝箱特效
    --  local eff_box=G_addOneEff(reward_pre, ccp(46,42), 10, "ac_fshh_eff_box", {blendInfo={GL_SRC_ALPHA,GL_ONE},anchorCcp=ccp(0.5,0.5)})
    --  eff_box:setVisible(false)
    --  self.eff_box = eff_box

    self.flickEff = G_addRectFlicker3(reward_pre,5,100,100,ccp(50,50),5)

    local tf1 = G_addSp(reward_pre,ccp(-30,12),"ac_fshh_db.png",{anchorCcp = ccp(0.5,0.5)})
    local tf_tips --= G_addWrapLb(tf1, ccp(44,11.5),getlocal("ac_fshh_db_tips"), G_getLS(20,18),G_SW, {anchorCcp=ccp(0.5,0.5), lbType="center"})
    self.upSp = tf1
     --进度
     local proSpr = AddProgramTimer(self.topNodeLayer,ccp(G_SW/2 - 35,G_SH - 260),101,102,nil,"ac_yjqx_pro_f.png","ac_yjqx_pro.png",103,1.1)
     self.timerSprite = tolua.cast(self.topNodeLayer:getChildByTag(101),"CCProgressTimer")
    if  G_isGermony() then
        pf:setScaleY(1.2)
        tf1:setOpacity(0)
        tf_tips = G_addWrapLb(reward_pre, ccp(G_getW(reward_pre),-20),getlocal("ac_fshh_db_tips"), G_getLS(20,18),G_SW, {anchorCcp=ccp(1,0.5), lbType="right"})
    else
        tf_tips = G_addWrapLb(tf1, ccp(44,11.5),getlocal("ac_fshh_db_tips"), G_getLS(20,18),G_SW, {anchorCcp=ccp(0.5,0.5), lbType="center"})
    end
    self.tf_tips = tf_tips
end

function acFshhTab1:initMidShipNode()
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

    local shipList = acFshhVoApi:getShipData()
    local isBegin = acFshhVoApi:isBegin()
    local posCfg = {
       {pos1 = ccp(-363,(G_SH - 106)),pos2 = ccp(205,G_SH - (428)),pos3 = ccp(234,38.5)}, 
       {pos1 = ccp(-106,(G_SH - 147)),pos2 = ccp(462,G_SH - (469)),pos3 = ccp(169,49.5)},
       {pos1 = ccp(-315,(G_SH - 235)),pos2 = ccp(253,G_SH - (557)),pos3 = ccp(149,106.5)},
       {pos1 = ccp(-433,(G_SH - 351)),pos2 = ccp(135,G_SH - (673)),pos3 = ccp(64,98.5)},
       {pos1 = ccp(-113,(G_SH - 431)),pos2 = ccp(455,G_SH - (753)),pos3 = ccp(48,126.5)},
    }

    local function moveAni2(sp,pos,tw)
        local moveTo1 = CCMoveBy:create(1,ccp(0,-3))
        local moveTo2 = CCMoveBy:create(1,ccp(0,3))
        local rota1 = CCRotateBy:create(0.5,-0.5)
        local rota2 = CCRotateTo:create(0.5,0)
        local rota3 = CCRotateBy:create(0.5,0.5)
        local rota4 = CCRotateTo:create(0.5,0)
      
        local carray=CCArray:create()
        carray:addObject(moveTo1)
        carray:addObject(rota1)
        carray:addObject(rota2)
        local spawn1=CCSpawn:create(carray)

        local carray2=CCArray:create()
        carray2:addObject(moveTo2)
        carray2:addObject(rota3)
        carray2:addObject(rota4)
        local spawn2=CCSpawn:create(carray2)

        local seq=CCSequence:createWithTwoActions(spawn1,spawn2)
        sp:runAction(CCRepeatForever:create(seq))
    end

    local function moveAni(sp,pos,tw)
        local moveTo = CCMoveTo:create(0.5,pos)
        local callBack = CCCallFunc:create(function()
            moveAni2(sp,pos)
        end)
        local delay = CCDelayTime:create(0.3)
        local callBack2 = CCCallFunc:create(function()
            if tw then
                tw:setVisible(false)
            end
        end)
        local seq = G_getActionSequence({moveTo,callBack,delay,callBack2})
        sp:runAction(seq)
    end
    local shipCfg = acFshhVoApi:getShipCfg()
    local attackType = acFshhVoApi:getAcCfg("attackType")
    if isBegin and shipList then
        --船列表
        for key, value in pairs(shipList) do
            local cfg = posCfg[key]
            local tzcfg = posCfg[value[1]]
            local smType = shipCfg[key].hp == 200 and 2 or 1
            local shipNode = G_addNode(self.midNodeLayer, cfg.pos1, {anchorCcp = ccp(0.5,0.5),size = CCSizeMake(264,154)})
            local eff_tw=G_addOneEff(shipNode, ccp(5,135), 15, "newUI_boat_eff3_wave", {anchorCcp=ccp(0.5,0.5), delay = 0.16, rotation=-154.2})
            local eff_sb=G_addOneEff(shipNode, ccp(145,73), 10, "ac_fshh_eff_sb", {delay = 0.2,blendInfo={GL_SRC_ALPHA,GL_ONE},anchorCcp=ccp(0.5,0.5)})
            local shipIcon = G_addSp(shipNode,ccp(0,0),"ac_fshh_ship1.png",{anchorCcp = ccp(0,0)})
            local eff_sw=G_addOneEff(shipNode, ccp(135,116), 10, "ac_fshh_eff_zwzt", {blendInfo={GL_SRC_ALPHA,GL_ONE_MINUS_SRC_ALPHA},anchorCcp=ccp(0.5,0.5)})
            local shipTz =  G_addSp(shipNode,ccp(tzcfg.pos3.x,tzcfg.pos3.y),"ac_fshh_tz_1.png",{scale = 0.4,anchorCcp = ccp(0.5,0.5)})
            local shipMask = G_addSp(shipNode,ccp(0,0),"ac_fshh_mask0.png",{anchorCcp = ccp(0,0)})
            local eff_zh=G_addOneEff(shipNode, ccp(125,110), 10, "ac_fshh_eff_zh", {blendInfo={GL_SRC_ALPHA,GL_ONE},anchorCcp=ccp(0.5,0.5)})
            local eff_sm=G_addOneEff(shipNode, ccp(145,73), 10, "ac_fshh_eff_sm"..smType.."_", {blendInfo={GL_SRC_ALPHA,GL_ONE},anchorCcp=ccp(0.5,0.5)})
            local eff_smMask=G_addOneEff(shipNode, ccp(129.5,79), 10, "ac_fshh_eff_sm3_", {blendInfo={GL_SRC_ALPHA,GL_ONE},anchorCcp=ccp(0.5,0.5)})
            local eff_a4=G_addOneEff(shipNode, ccp(142,86), 10, "ac_fshh_eff_b_cx", {blendInfo={GL_SRC_ALPHA,GL_ONE},anchorCcp=ccp(0.5,0.5)})
            local eff_a5=G_addOneEff(shipNode, ccp(142,86), 10, "ac_fshh_eff_y_cx", {blendInfo={GL_SRC_ALPHA,GL_ONE},anchorCcp=ccp(0.5,0.5)})
            local scoreNode = self:setNumPicture(shipCfg[key].score)
            scoreNode:setPosition(ccp(152,141))
            shipNode:addChild(scoreNode,1)
            self.shipList[key] = {scoreNode = scoreNode,eff_tw = eff_tw,eff_a5 = eff_a5,eff_a4 = eff_a4,eff_smMask = eff_smMask,eff_sb = eff_sb,eff_sw = eff_sw,eff_zh = eff_zh,eff_sm = eff_sm,sPos = cfg.pos2,shipNode = shipNode,shipIcon=shipIcon,shipTz =shipTz,shipMask = shipMask}
            
            eff_sm:setVisible(false)
            eff_zh:setVisible(false)
            eff_sw:setVisible(false)
            eff_smMask:setVisible(false)
            eff_a4:setVisible(false)
            eff_a5:setVisible(false)
            eff_tw:setVisible(false)
            scoreNode:setVisible(false)
            local state = acFshhVoApi:getShipState(key)
            if state == 3 then      --死亡
                if attackType == 1 then --攻击
                    self:hideShip(key)
                    self:showOverState(key)
                else                    --保护
                    eff_a5:setVisible(true)
                end
                shipNode:setPosition(cfg.pos2)
            elseif state == 2 then  --着火
                if attackType == 1 then --攻击
                    self:showZhEff(key)
                else
                    eff_a4:setVisible(true)
                end
                shipNode:setPosition(cfg.pos2)
            end
            if state ~= 3 then
                eff_tw:setVisible(true)
                moveAni(shipNode, cfg.pos2,eff_tw)
            end
        end
    else
        self.showNodeLayer = CCLayer:create()
        self.showNodeLayer:setAnchorPoint(ccp(0,0))
        self.showNodeLayer:setPosition(0, 0)
        self.bgLayer:addChild(self.showNodeLayer)
        local arr = {"ac_fshh_ship1.png","ac_fshh_ship2.png"}
        --没开局展示几条小船
        for key, value in pairs(posCfg) do
            local cfg = posCfg[key]
            local str = arr[key]
            if not str then
                str =  math.random(1, 10) > 5 and "ac_fshh_ship1.png" or "ac_fshh_ship2.png"
            end
            local shipNode = G_addNode(self.showNodeLayer, value.pos2, {anchorCcp = ccp(0.5,0.5),size = CCSizeMake(264,154)})
            local eff_sb=G_addOneEff(shipNode, ccp(145,73), 10, "ac_fshh_eff_sb", {delay = 0.2,blendInfo={GL_SRC_ALPHA,GL_ONE},anchorCcp=ccp(0.5,0.5)})
            local shipIcon = G_addSp(shipNode,ccp(0,0),str,{anchorCcp = ccp(0,0)})
        end
    end
end

function acFshhTab1:initBottomNode()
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

    local function openFunc()
        local isFree = acFshhVoApi:isFree()
        local hhNum = acFshhVoApi:getProNum("a1")
        
        if not isFree and hhNum <= 0 then
            G_showTipsDialog(getlocal("ac_fshh_open_tips"))
            do return end
        end
        local function openCallBack(fn,data)
            local ret,sData=base:checkServerData(data)
            if ret==true and sData.data.fshh then
                acFshhVoApi:updateData(sData.data.fshh)
                if G_checkCanRrefreshAfterRequest(self,{layerType="CCLayer"})== true then
                    self:initMidShipNode()
                    self:updateUI()
                end
                G_dadian2("ac_fshh_draw")
            end
        end
        socketHelper:fshh_opening(openCallBack)
    end

    --开局按钮
    local isFree = acFshhVoApi:isFree()
    local oimg = isFree and "ac_fshh_mf.png" or "ac_fshh_start.png"
    local openBtn,me,openLb = G_addBtn(self.bgLayer,self.layerNum + 1,ccp(G_SW / 2,108),getlocal("ac_fshh_open_lb"),oimg,oimg,openFunc,{lbTag = 99,fsize = 24,anchorCcp = ccp(0.5,0.5)})
    openLb:setPositionY(openLb:getPositionY() + 10)
    local drawPropCfg = acFshhVoApi:getAcCfg("drawProp")
    local drawProp = FormatItem(drawPropCfg,nil,true)[1]
    local openProNode = CCNode:create()
    openProNode:setAnchorPoint(ccp(0,0))
    openProNode:setContentSize(openBtn:getContentSize())
    openProNode:setPosition(openBtn:getPosition())
    openBtn:addChild(openProNode)
    local item = G_addItem(openProNode,self.layerNum +1,ccp(G_getW(openBtn) / 2,G_getH(openBtn) - 10),50,drawProp,{isNoBg = true,anchorCcp = ccp(1,0)})
    local a1Num = acFshhVoApi:getProNum("a1")
    local proNum = G_addWrapLb(openProNode, ccp(G_getPx(item) + 7,G_getH(openBtn) + 12),a1Num .. "/" ..drawProp.num, G_getLS(20,18),G_SW, {anchorCcp=ccp(0,0.5), lbType="left"})
    self.openBtn = openBtn
    self.openProNode = openProNode
    self.openProNum = proNum
    --攻击道具
    local attackList = acFshhVoApi:getAttackProList()
    self.attackProInfo = attackList
    local sc = 157
    for key, value in pairs(attackList) do
        local gold
        local x = sc + (key - 1) * (131 + 40)
        local img = key == 2 and "ac_fshh_pfo_frame1.png" or "ac_fshh_pfo_frame.png"
        local ibg = G_addSp(self.bottomNodeLayer,ccp(x,G_isIPad(95,125)),img,{anchorCcp = ccp(0.5,0.5)})
        local item = G_addItem(self.bottomNodeLayer,self.layerNum,ccp(x,G_getPy(ibg) + 11),self.proSize,value,{isNoBg = true,anchorCcp = ccp(0.5,0.5)})
        local proNum = G_addWrapLb(ibg, ccp(G_getW(ibg) / 2,5),"x" ..value.num, G_getLS(22,20),130, {anchorCcp=ccp(0.5,0), lbType="center"})
        if value.key == "a7" then
    	    gold = G_addSp(ibg, ccp(42,20), "IconGold.png", {opacity = 0,scale =1, childNum=1,anchorCcp = ccp(0.5,0.5)})
        end
        self.attackProList[key] = {gold = gold,icon = item,proNum = proNum,tPos = {x = x,y = 125},sPos = ccp(x,G_getPy(item))}
    end

    local function tmpHandler(...)
        return self:touchEvent(...)
    end
    self.TouchNodeLayer = CCLayer:create()
    self.TouchNodeLayer:setAnchorPoint(ccp(0,0))
    self.TouchNodeLayer:setPosition(0, 0)
    self.TouchNodeLayer:setTouchPriority(-(self.layerNum-1)*20-3)
    self.TouchNodeLayer:setTouchEnabled(true)
    self.TouchNodeLayer:registerScriptTouchHandler(tmpHandler,false,-(self.layerNum-1)*20-3,true)
    self.bottomNodeLayer:addChild(self.TouchNodeLayer,2)

    G_addWrapLb(self.bottomNodeLayer, ccp(G_SW / 2,G_isIPad(20,45)),getlocal("ac_fshh_cz_tips3"), G_getLS(20,18),G_SW, {fColor = ccc3(216,124,93),anchorCcp=ccp(0.5,0.5), lbType="center"})
end

function acFshhTab1:touchEvent(fn,x,y,touch)
    if fn=="began" then
        if self.touchEnable==false or self.firstOldPos~=nil then
            return 0
        end
        local tIcon,tId= self:isHasIconWithPos(x,y)
        if tIcon==nil or tId==0 then
           return 0
        end
        self.touchedIcon=tIcon
        self.touchedId=tId
        local key = self.attackProInfo[self.touchedId].key
        local proNum = acFshhVoApi:getProNum(key)
        if key ~= "a7" and proNum<=0 then   --观察道具可以购买
            return 0
        end
        self.isMoved=false
        self.firstOldPos=CCDirector:sharedDirector():convertToGL(touch:getLocationInView())
        self.touchedIcon:setPosition(self.firstOldPos)
        return 1
    elseif fn=="moved" then
        if self.touchEnable==false then
            do return end
        end
        self.isMoved=true
        local curPos=CCDirector:sharedDirector():convertToGL(touch:getLocationInView())
        local moveDisPos=ccpSub(curPos,self.firstOldPos)
        if (math.abs(moveDisPos.y)+math.abs(moveDisPos.x))<15 then
            self.isMoved=false
            do return end
        end
        -- self.autoMoveAddPos= ccp((curPos.x-self.firstOldPos.x),(curPos.y-self.firstOldPos.y)*3)
        local tmpPos=ccpAdd(ccp(self.touchedIcon:getPosition()),moveDisPos)
        self.touchedIcon:setPosition(ccp(tmpPos.x,tmpPos.y))
        self.firstOldPos=curPos

        local tIcon,tId = self:isHasIconWithPos(self.touchedIcon:getPositionX(),self.touchedIcon:getPositionY(),true)
        if tIcon~=nil and tId~=0  then
            local state = acFshhVoApi:getShipState(tId)
            self:resetSmEffect()
            if state ~= 3 then
                if self:checkShowMask(tId) then
                    if self.shipList[tId].eff_smMask:isVisible()==false then
                        self.shipList[tId].eff_smMask:setVisible(true)
                    end
                else
                    if self.shipList[tId].eff_sm:isVisible()==false then
                        self.shipList[tId].eff_sm:setVisible(true)
                    end
                end
            end
        else
            self:resetSmEffect()
        end
    elseif fn=="ended" then
        if self.touchEnable==false then
            do
                return
            end
        end

        if self.isMoved==false then
            local tIcon,tId= self:isHasIconWithPos(x,y)
            if tIcon==nil or tId==0 then
            else
                local info = self.attackProInfo[tId]
                 propInfoDialog:create(sceneGame,info,self.layerNum+1,nil,nil)
            end
        end

        local tIcon,tId = self:isHasIconWithPos(self.touchedIcon:getPositionX(),self.touchedIcon:getPositionY(),true)
        if tIcon~=nil and tId~=0 then
            local state = acFshhVoApi:getShipState(tId)
            if state~= 3 then
            self:showAttackEffect(tId)
            end
        end
        self.firstOldPos = nil
        self:resetSmEffect()
        self:resetAttackProPos()
    end
end

function acFshhTab1:showAttackEffect(tId)
    -- a2 无人机 a3火炮 a4小护盾 a5大护盾 a7 --观察
    -- G_showLoginLoading()
    self.touchEnable=false
    base:addTimeOutEvent(self)
    local key = self.attackProInfo[self.touchedId].key

    if key == "a7" then
        self:refreshMask(tId)
        -- G_cancleLoginLoading()
        do return end
    end

    local effCfg = {
        {a2 = ccp(204,449),a3 = ccp(470,225),mz = ccp(202,410)},
        {a2 = ccp(466,499),a3 = ccp(732,275),mz = ccp(464,460)},
        {a2 = ccp(253,591),a3 = ccp(519,367),mz = ccp(251,552)},
        {a2 = ccp(135,696),a3 = ccp(401,472),mz = ccp(133,657)},
        {a2 = ccp(454,781),a3 = ccp(720,557),mz = ccp(452,742)},
    }

    local imgCfg = {
        a2 = {img = "ac_fshh_eff_wrj",max = 11,rotation = 0},
        a3 = {img = "ac_fshh_eff_dd",max = 7,rotation = 145},
        mz = {img = "ac_fshh_eff_mz",max = 10,rotation = 0},
    }

    local hideMask = function ()
        local state = acFshhVoApi:getShipState(tId)
        if state == 3 then
            self.shipList[tId].shipMask:setVisible(false)
        end
    end

    local canback = function ()
        self.touchEnable=true
    end

    if key == "a4" or key == "a5" then
        local attackFunc = function ()
            hideMask()
            self:showTwoEffect(tId,true)  --保护
        end
        acFshhVoApi:attack(tId,key,attackFunc,canback)
        do return end
    end

    local posData = effCfg[tId]
    local posCfg = posData[key]
    local imgData = imgCfg[key]
    local attackFunc = function ()
        hideMask()
        local efffunc = function ()    --无人机没有命中特效
            self:showTwoEffect(tId)
        end
        G_addOneEff(self.bgLayer, ccp(posCfg.x,G_SH - posCfg.y),imgData.max, imgData.img, {callBack = efffunc,rotation = imgData.rotation,isOne = true,blendInfo={GL_SRC_ALPHA,GL_ONE},childNum = 10,anchorCcp=ccp(0.5,0.5)})
        if key == "a3" then --炮弹      --炮弹增加个命中效果
            G_DelayTime(self.bgLayer,function ()
                self:showTwoEffect(tId)
                G_addOneEff(self.bgLayer, ccp(posData.mz.x,G_SH - posData.mz.y),imgCfg.mz.max, imgCfg.mz.img, {callBack = function () end,rotation = 0,isOne = true,blendInfo={GL_SRC_ALPHA,GL_ONE},childNum = 10,anchorCcp=ccp(0.5,0.5)})
            end)
        end
    end
    
    acFshhVoApi:attack(tId,key,attackFunc,canback)
end

function acFshhTab1:showHdEff(tId,key)
    local str = key == "a4" and "ac_fshh_eff_b_chux" or "ac_fshh_eff_y_chux"
    local str_1 = key == "a4" and "a5" or "a4"
    local shipNode = self.shipList[tId].shipNode
    G_addOneEff(shipNode, ccp(125,110), 10, str, {isOne = true,blendInfo={GL_SRC_ALPHA,GL_ONE},anchorCcp=ccp(0.5,0.5)})
    G_DelayTime(self.bgLayer,function ()
        self.shipList[tId]["eff_" .. key]:setVisible(true)
        self.shipList[tId]["eff_" .. str_1]:setVisible(false)
        self.touchEnable=true
        local state = acFshhVoApi:getShipState(tId)
        if state == 3 then
            self.shipList[tId].scoreNode:setVisible(true)
        end
        G_DelayTime(self.bgLayer,function ()
            self:checkOver()
        end,0.3)
    end)
end

function acFshhTab1:refreshMask(tId)
    local findNum = acFshhVoApi:getShipData()[tId][3]
    local findTimes = acFshhVoApi:getAcCfg("findTimes")
    if findNum >= findTimes then
        G_showTipsDialog(getlocal("ac_fshh_find_tips"))
        self.touchEnable=true
        return 
    end

    local req_find = function()
        local function findFunc(fn,data)
            local ret,sData=base:checkServerData(data)
            if ret==true and sData.data.fshh then
                acFshhVoApi:updateData(sData.data.fshh)
                if G_checkCanRrefreshAfterRequest(self,{layerType="CCLayer"})== true then
                    local shipMask = self.shipList[tId].shipMask
                    if shipMask then
                        local type = acFshhVoApi:getShipData()[tId][3] or 0
                        local shipImg = "ac_fshh_mask" .. type .. ".png"
                        G_changeSprite(shipMask,shipImg)
                    end
                    self:refreshFindProNum()
                    G_dadian2("ac_fshh_find")
                    self.touchEnable=true
                else
                    self.touchEnable=true
                end
            end
        end
        socketHelper:fshh_find(tId,findFunc)
    end
    local costNum = acFshhVoApi:getFindCostNum()
    if costNum > 0 then     --需要购买观察次数
        local canback = function ()
            self.touchEnable=true
        end
        local onConfirm = function()
            local callBack = function()
                req_find()
            end
            acFshhVoApi:buyFind(callBack,canback)
        end
        local able =  G_getCache(self.markKey)
        if able ~= "" then
            onConfirm()
        else
            local item={u={gems = costNum}}
            item=FormatItem(item)[1]
            local tipStr = getlocal("ac_fshh_getDialog_cost_tips", {item.num, item.name, 1})
            local ptb = {
                tipStr = tipStr,
                isMark = true,
                markKey = self.markKey,
                closeCallBack = function()
                    self.touchEnable=true
                end
            }
            warAirShipVoApi:showUseDialog(self.layerNum, item, onConfirm,1,ptb)
        end
    else
        req_find()
    end
end

function acFshhTab1:showTwoEffect(tId,isHd)
    local state = acFshhVoApi:getShipState(tId)
    if isHd then            
        if state == 2 then
            self:showHdEff(tId,"a4")        --小护盾
        elseif state == 3 then
            self:showHdEff(tId,"a5")        --大护盾
        end
    else
        if state == 2 then      --破损着火特效
            self:showZhEff(tId)  
            self:checkOver()
        elseif state == 3 then  --播放死亡特效 --死亡后要弹结算面板的后刷新界面
            self:showOverEff(tId)
        end
    end
end

function acFshhTab1:showZhEff(tId)
    local eff_zh = self.shipList[tId].eff_zh
    eff_zh:setVisible(true)
    self:showFadeIn(eff_zh)
    -- G_cancleLoginLoading()
end

function acFshhTab1:showOverState(tId)
    local eff_sw = self.shipList[tId].eff_sw
    self.shipList[tId].scoreNode:setVisible(true)
    eff_sw:setVisible(true)
    self:showFadeIn(eff_sw,0.3)
end

function acFshhTab1:showOverEff(tId)
    self.shipList[tId].eff_zh:setVisible(false)
    
    local overPos = {ccp(210,G_SH - 415), ccp(472,G_SH -465), ccp(259,G_SH -557), ccp(141,G_SH - 662), ccp(460,G_SH - 747)}
    G_addOneEff(self.bgLayer, overPos[tId],13, "ac_fshh_eff_zwbz", {isOne = true,blendInfo={GL_SRC_ALPHA,GL_ONE_MINUS_SRC_ALPHA},childNum = 10,anchorCcp=ccp(0.5,0.5)})
    G_DelayTime(self.bgLayer,function () 
        self:hideShip(tId) 
        self:checkOver()
    end)
    self:showOverState(tId)
end

function acFshhTab1:checkOver()
    local isOver = acFshhVoApi:isOver()
    if isOver == true and not self.isShowResult then
        self.isShowResult = true
        self:refreshProNum()
        --结算
        local reward1,reward2 = acFshhVoApi:getEndReward()
        local params = {
            layerNum = self.layerNum + 1,
            dataTb = {
                [1] = reward1,
                [2] = reward2,
            }, 
            closeCallBack = function ()
                self.isShowResult = false
                self:initTopProNode()
                self:initMidShipNode()
                self:initBottomNode()
                self:updateUI()
                self.parent:refreshRedPoint()
            end
        }
        acFshhVoApi:showResultDialog(params)
    else
        self:updateUI()
    end
    self.touchEnable=true
end

function acFshhTab1:hideShip(tId)
    self.shipList[tId].eff_sb:setVisible(false)
    self.shipList[tId].shipTz:setVisible(false)
    self.shipList[tId].shipMask:setVisible(false)
    self.shipList[tId].shipIcon:setVisible(false)
end

function acFshhTab1:isHasIconWithPos(x,y,isMoveEnd)
    local tIcon = nil
    local idx = 0
    if isMoveEnd==true then
        for i=1,5 do
            local tempIcon = self.shipList[i].shipNode
            local tPos = self.shipList[i].sPos
            local tRect = CCRect(tPos.x - self.shipSize.w / 2,tPos.y- self.shipSize.h / 2,self.shipSize.w,self.shipSize.h)
            if tRect:containsPoint(ccp(x,y))==true then
                return tempIcon,i
            end
        end
    else
        for i=1,3 do
            local tempIcon = self.attackProList[i].icon
            local tPos = self.attackProList[i].sPos
            local tRect = CCRect(tPos.x - self.proSize / 2,tPos.y- self.proSize / 2,self.proSize,self.proSize)
            if tRect:containsPoint(ccp(x,y))==true then
                return tempIcon,i
            end
        end
    end
    return tIcon,idx
end

function acFshhTab1:resetAttackProPos()
    for key, value in pairs(self.attackProList) do
        value.icon:setPosition(value.sPos)
    end
end

function acFshhTab1:refreshFindProNum()
    local value = self.attackProList[3]
    local num = acFshhVoApi:getProNum("a7")
    local findNum = acFshhVoApi:getFindCostNum()
    if num <= 0 then        --显示钻石
        value.gold:setOpacity(255)
        value.proNum:setPositionX(77)
        value.proNum:setString("x" ..findNum)
        value.proNum:setFontSize(G_getLS(22,20))
        value.proNum:setColor(G_ColorWhite)
        value.proNum:setPositionY(5)
    else                    --显示免费
        value.gold:setOpacity(0)
        value.proNum:setPositionX(65.5)
        value.proNum:setFontSize(G_getLS(19,17))
        value.proNum:setString(getlocal("daily_lotto_tip_2"))
        value.proNum:setColor(ccc3(0,255,0))
        value.proNum:setPositionY(8)
    end
end


--展示哪个扫描效果
function acFshhTab1:checkShowMask(tId)
    local able = false
    local sm = acFshhVoApi:getShipData()[tId][3]
    if sm >= 4 then
        able = false
    else
        able = true
    end
    return able
end

function acFshhTab1:resetSmEffect()
    for key, value in pairs(self.shipList) do
        value.eff_sm:setVisible(false)
        value.eff_smMask:setVisible(false)
    end
end

function acFshhTab1:showFadeIn(node,time)
    local time = time or 0.2
    local fadeIn=CCFadeIn:create(1)
    local seq = G_getActionSequence({fadeIn})
    node:runAction(seq)
end

function acFshhTab1:setNumPicture(num)
    local numNode = CCNode:create()
    numNode:setAnchorPoint(ccp(0.5,0.5))
    local len = string.len(tostring(num))
    local total = tonumber(num)
    local beginNum = CCSprite:createWithSpriteFrameName("ac_zshp_card_num_jia.png")
    beginNum:setAnchorPoint(ccp(0,0.5))
    beginNum:setPosition(ccp(0,0))
    numNode:addChild(beginNum)
    local MW = G_getW(beginNum,true)
    for i = 1,  len do
        local lastNum = math.floor(total / math.pow(10, len - i))
        total = total % math.pow(10, len - i)
        local numspr  = CCSprite:createWithSpriteFrameName("ac_zshp_card_num_"..lastNum..".png")
        numspr:setAnchorPoint(ccp(0,0.5))
        numspr:setPositionX(MW)
        MW = MW + G_getW(numspr,true)
        numNode:addChild(numspr)
    end
    numNode:setContentSize(CCSize(MW,1))
    numNode:setScale(0.4)
    return numNode
end

--propInfoDialog:create(sceneGame,item,layerNum+1,nil,nil,addDesc)
function acFshhTab1:dispose()
    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer=nil
    end
end

function acFshhTab1:timeOutCallBack()
    self.touchEnable=true
    base:removeTimeOutEvent(self)
end
