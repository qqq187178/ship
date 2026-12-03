acDdpTab1 = {}

function acDdpTab1:new()
    local nc = {}
    setmetatable(nc, self)
    self.__index = self
    self.typeArr = {}
    self.bonus = {}
    self.midArr = {}
    self.bottomArr = {}
    self.locked = {}
    self.isClick = true
    return nc
end

function acDdpTab1:init(layerNum, parent)
    self.bgLayer = CCLayer:create()
    self.layerNum = layerNum
    self.parent = parent
    
    self:initView()
    return self.bgLayer
end

function acDdpTab1:initView()
    self.vo = acDdpVoApi:getAcVo()
    self:initTopNode()
    self:initMidNode()
    self:refreshMidNode(true)   
    self:initBottomNode()
    self:refreshBottomNode()
   
    -- local reward = acDdpVoApi:getAcCfg("drawPool1")
    -- local reward1 = FormatItem(reward, nil, true)
    -- local params = {
    --     layerNum = self.layerNum + 1,
    --     dataTb = reward1,
    --     closeCallBack = function ()

    --     end
    -- }
    -- acDdpVoApi:showResultDialog(params)
    local touchDialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackBg.png",CCRect(2,2,2,2),function()end)
    touchDialogBg:setTouchPriority(-(self.layerNum-1)*20-20)
    local rect=CCSizeMake(G_SW,G_VisibleSizeHeight-215)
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

function acDdpTab1:tick()
    self:setMask()
end

function acDdpTab1:setMask()
    if acDdpVoApi:acIsStop()==true then
        self.touchDialogBg:setVisible(true)
        self.touchDialogBg:setPosition(ccp(0,0))
    else
        self.touchDialogBg:setVisible(false)
        self.touchDialogBg:setPosition(ccp(9999,0))
    end
end

function acDdpTab1:initTopNode()
    if self.topNodeLayer and  G_isNull(self.topNodeLayer) == false then
        self.topNodeLayer:removeFromParentAndCleanup(true)
        self.topNodeLayer = nil
    end
    self.topNodeLayer = CCLayer:create()
    self.topNodeLayer:setAnchorPoint(ccp(0,0))
    self.topNodeLayer:setPosition(0, 0)
    self.bgLayer:addChild(self.topNodeLayer)

    local cbg = G_addSp_noPlist(self.topNodeLayer, "public/acDdp/ac_ddp_mid_bg.png", ccp(G_SW /2, G_SH-475), {childNum = -1,anchorCcp=ccp(0.5, 0.5)})

    --蓝色底 黄色线
    local md = 68
    local my = 274
    local lmy = 306
    for i = 1,7 do
        local y = G_SH - (i-1) * md - my
        local ly = G_SH - (i-1) * md - lmy
        local img = i < 7 and "ac_ddp_ld.png" or "ac_ddp_hd.png"
      
        local spf = G_addSp(self.topNodeLayer,ccp(G_SW / 2,y),img,{childNum = -1,anchorCcp = ccp(0.5,0.5)})
        local spl = G_addSp(self.topNodeLayer,ccp(158.5,ly),"ac_ddp_line.png",{anchorCcp = ccp(0.5,0.5)})
        spl:setVisible(i ~= 7)
    end


    local function iconClick(t1,t2,tag)
        local ln = 4
        if tag == 14 then
            return 
        end
        local drawPool = acDdpVoApi:getAcCfg("drawPool" ..tag)
        local size = SizeOfTable(FormatItem(drawPool,nil,true)) 
        local th = math.ceil(size / ln) * 130  + 180
        local ptb = {
            showProNum = true,
            okBtnStr = getlocal("confirm"),
            okFunc = function () end,
        }
        local descStr = getlocal("ac_double112019_sharerReward")
        G_showReward5(self.layerNum+5, CCSizeMake(540, th), descStr,drawPool,getlocal("ac_jjhd_award"), ln ,ptb)
    end

    local function typeClick(t1,t2,tag)
        self:typeClickBack(tag)
    end

    local posCfg = {
        left = {ipos = ccp(58,32),spos = ccp(126,34),tpos = ccp(211,34)},
        right = {ipos = ccp(327,32),spos = ccp(406,34),tpos = ccp(503,34)}
    }
    local inleft = {1,2,3,4,5,6,14}
    local inpos = {1,2,3,4,5,6,1,2,3,4,5,6,7,7}
    local scArr = {0.7,0.7,0.7,0.7,0.7,0.7}  --缩放
    --13个类型
    local blendInfo = {GL_SRC_ALPHA,GL_ONE}
    for i = 1,14 do
        local num = inpos[i]
        local y = G_SH - (num-1) * md - my
        local icon_img = "ac_ddp_type" .. i .. ".png"
        local eff_img = "ac_ddp_eff_lg_"
        local max = 20
        if i == 13 then
            max= 10
            eff_img = "ac_ddp_eff_5x_"
            blendInfo = {GL_SRC_ALPHA,GL_ONE_MINUS_SRC_ALPHA}
        end
        if i == 14 then
            max= 10
            eff_img = "ac_ddp_eff_35x_"
            blendInfo = {GL_SRC_ALPHA,GL_ONE_MINUS_SRC_ALPHA}
        end
        local pos =  G_table_contains(inleft,i) and posCfg.left or posCfg.right
        local offsetx = G_table_contains(inleft,i) and 0 or 10
        local node = G_addNode(self.topNodeLayer, ccp(G_SW / 2,y), {childNum = 1,anchorCcp=ccp(0.5,0.5),size = CCSizeMake(576,65)})
        local sp_icon = G_addSp(node,pos.ipos,icon_img,{tag = i,callFun=iconClick,layerNum = self.layerNum,scale = 0.7,anchorCcp = ccp(0.5,0.5)})
        local eff_sg=G_addOneEff(sp_icon, getCenterPoint(sp_icon), max, eff_img, {scale = 1.45,blendInfo=blendInfo,anchorCcp=ccp(0.5,0.5)})
        local sp_state = G_addSp(node,ccp(pos.spos.x - offsetx,pos.spos.y),"ac_ddp_state1.png",{tag = i,callFun=typeClick,layerNum = self.layerNum + 1,anchorCcp = ccp(0.5,0.5)})
        local eff_kx=G_addOneEff(sp_state,getCenterPoint(sp_state), 10, "ac_ddp_eff_kx_", {blendInfo={GL_SRC_ALPHA,GL_ONE},anchorCcp=ccp(0.5,0.5)})
        local lb_state = G_addLb(sp_state,getCenterPoint(sp_state),"无",18,{anchorCcp = ccp(0.5,0.5)})
        local lb_type = G_addWrapLb(node, ccp(pos.tpos.x - offsetx,pos.tpos.y),"",G_getLS(16,14),150, {anchorCcp=ccp(0.5,0.5), lbType="center", childNum=1})
        eff_sg:setVisible(false)    --扫光
        eff_kx:setVisible(false)    --可选
        local temp = {eff_kx = eff_kx,eff_sg = eff_sg,sp_icon = sp_icon,sp_state = sp_state,lb_state = lb_state,lb_type = lb_type}
        if i <= 13 then
            self.typeArr[i] = temp
        else
            lb_type:setPositionX(pos.tpos.x - offsetx + 13)
            self.bonus = temp
        end
    end
end

function acDdpTab1:refreshTopNode()
    local ddcfg = acDdpVoApi:getAcCfg("ddp")
    for key, value in pairs(self.typeArr) do 
        local cfg = ddcfg[key]
        local state,score = acDdpVoApi:checkTypeState(key)
        local s_lb = state == 1 and getlocal("alliance_info_content") or score
        value.lb_state:setString(s_lb)

        local params 
        if type(cfg.para) == "table" then
            params = {cfg.para[1],cfg.para[2]}
        else
            params = {cfg.para,cfg.para}
        end
        value.eff_kx:setVisible(state == 2)
        value.sp_state:setOpacity(state == 2 and 0 or 255)
        value.eff_sg:setVisible(state == 3)
        value.lb_type:setString(getlocal("ac_ddp_rule"..cfg.des,params))
        G_changeSprite(value.sp_state,"ac_ddp_state" .. state .. ".png")
        value.lb_state:setPosition(getCenterPoint(value.sp_state))
    end

    --刷新bonus
    local bState,cur,max = acDdpVoApi:checkBonusState()
    local img = bState == 1 and "ac_ddp_type14.png" or "ac_ddp_type14_1.png"
    G_changeSprite(self.bonus.sp_icon,img)
    self.bonus.lb_type:setString(getlocal("ac_ddp_rule7"))
    self.bonus.lb_state:setString(cur .. "/" .. max)
    self.bonus.eff_sg:setVisible(bState == 2)
    G_changeSprite(self.bonus.sp_state,"ac_ddp_zf" .. bState .. ".png")
    self.bonus.lb_state:setPosition(getCenterPoint(self.bonus.sp_state))
end

function acDdpTab1:initMidNode()
    if self.midNodeLayer and  G_isNull(self.midNodeLayer) == false then
        self.midNodeLayer:removeFromParentAndCleanup(true)
        self.midNodeLayer = nil
    end
    self.midNodeLayer = CCLayer:create()
    self.midNodeLayer:setAnchorPoint(ccp(0,0))
    self.midNodeLayer:setPosition(0, 0)
    self.bgLayer:addChild(self.midNodeLayer)

    local function cardClick(t,t2,tag)
        self:cardClickBack(tag)
    end

    local lcd = G_addSp(self.midNodeLayer,ccp(G_SW / 2,G_SH - 746),"ac_ddp_lcd.png",{anchorCcp = ccp(0.5,0.5)})
    local lc_lb = G_addWrapLb(lcd, getCenterPoint(lcd),"",18,G_SW, {fColor = ccc3(254,255,154),anchorCcp=ccp(0.5,0.5), lbType="center", childNum=1})
    self.lc_lb = lc_lb

    --筛子底
    local x = 61.5
    local sz_d = G_addSp(self.midNodeLayer,ccp(G_SW / 2,G_SH - 815),"ac_ddp_szd.png",{anchorCcp = ccp(0.5,0.5)})
    for i = 1,5 do
        local x = (i-1) * 98 + x
        local node = G_addNode(sz_d, ccp(x,48), {scale = 0.9,anchorCcp=ccp(0.5,0.5),size = CCSizeMake(98,98)})
        local icon = G_addSp(node,ccp(49,49),"ac_ddp_type2.png",{layerNum = self.layerNum,callFun = cardClick,anchorCcp = ccp(0.5,0.5),tag = i})
        local jb = G_addSp(icon,ccp(26,71),"ac_ddp_jb1.png",{anchorCcp = ccp(0.5,0.5)})
        local num_d = G_addLb(icon, ccp(19,75),"",25,{anchorCcp = ccp(0.5,0.5),fColor = ccc3(82,42,0),boldFlag = true})
        local num = G_addLb(icon, ccp(18, 77),"",25,{anchorCcp = ccp(0.5,0.5),fColor = ccc3(255,255,160),boldFlag = true})
        local lock = G_addSp(icon,ccp(49,49),"ac_ddp_lock.png",{anchorCcp = ccp(0.5,0.5)})
        self.midArr[i] = {num_d = num_d,node = node,lock = lock,icon = icon,sznum = num,jb = jb}
    end
end

function acDdpTab1:refreshMidNode(able)
    local dice = self.vo.dice[1] or {}
    for key, value in pairs(self.midArr) do
        value.icon:setScale(1)
        value.icon:setOpacity(255)
        value.icon:setPosition(ccp(49,49))
        value.icon:setVisible(true)
        value.node:setVisible(false)
        value.lock:setVisible(false)
        if G_table_contains(self.locked,key) then
            value.node:setVisible(true)
            value.lock:setVisible(true)
        end

        if dice[key] then
            if able then 
                value.node:setVisible(true)
            end
            value.num_d:setString(dice[key])
            value.sznum:setString(dice[key])
            G_changeSprite(value.jb,"ac_ddp_jb" .. dice[key] .. ".png")
            G_changeSprite(value.icon,"ac_ddp_type" .. dice[key] .. ".png")
        end
       
    end
    local cur,max,score = acDdpVoApi:getLcAnScore()
    self.lc_lb:setString(getlocal("ac_ddp_lb_lc",{cur,max,score}))

end

function acDdpTab1:refreshSz()
    local i = 1
    for key, value in pairs(self.midArr) do
        if G_table_contains(self.locked,key) then
        else
            self:showSzAni(value.node, value.icon,i)
            i = i + 1
        end
    end
    i = 1
end

function acDdpTab1:refreshSzMove(tag,callBack)
    local node = self.typeArr[tag].sp_state
    for key, value in pairs(self.midArr) do
        G_DelayTime(self.bgLayer,function() 
            self:showSzMove(value.icon,node,key,callBack)
        end,key * 0.3 - 0.3)
    end
end

function acDdpTab1:initBottomNode()
    if self.bottomNodeLayer and  G_isNull(self.bottomNodeLayer) == false then
        self.bottomNodeLayer:removeFromParentAndCleanup(true)
        self.bottomNodeLayer = nil
    end
   
    self.bottomNodeLayer = CCLayer:create()
    self.bottomNodeLayer:setAnchorPoint(ccp(0,0))
    self.bottomNodeLayer:setPosition(0, 0)
    self.bgLayer:addChild(self.bottomNodeLayer,1)
    
    local function btnClick(t,t2,tag)
        if G_checkClickEnable()==false then
            do
                return
            end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        self:btnClickBack(tag)
    end
      
    local function addClick(t,t2,tag)
        if G_checkClickEnable()==false then
            do
                return
            end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        self:addClickBack(tag)
    end
    --重投
    local ct_rd = FormatItem(acDdpVoApi:getAcCfg("Ritem"), nil, true)[1]
    local ct_node = G_addNode(self.bottomNodeLayer, ccp(123,G_SH - 950), {anchorCcp=ccp(0,0),size = CCSizeMake(156,82)})
    local ct_btn = G_addSp(ct_node,ccp(78,26),"newUI_btn5.png",{layerNum = self.layerNum,callFun = btnClick,anchorCcp = ccp(0.5,0.5),tag = 2})
    local ct_cost = G_addItem(ct_node,self.layerNum,ccp(22,68),50,ct_rd,{isNoBg = true,anchorCcp = ccp(0.5,0.5)})
    local ct_proLb = G_addLb(ct_node, ccp(78, 66),"",16,{anchorCcp = ccp(0.5,0.5)})
    local ct_add = G_addSp(ct_node,ccp(140,67),"newUI_plusBtn.png",{layerNum = self.layerNum,callFun = addClick,anchorCcp = ccp(0.5,0.5),tag = 2})
    local ct_lb = G_addWrapLb(ct_btn, getCenterPoint(ct_btn),getlocal("ac_ddp_lb_btn2"),22,G_SW, {anchorCcp=ccp(0.5,0.5), lbType="center", childNum=1})

    --继续投掷
    local tz_rd = FormatItem(acDdpVoApi:getAcCfg("Pitem"), nil, true)[1]
    local tz_node = G_addNode(self.bottomNodeLayer, ccp(360,G_SH - 950), {anchorCcp=ccp(0,0),size = CCSizeMake(156,82)})
    local tz_btn = G_addSp(tz_node,ccp(78,26),"newUI_btn4.png",{layerNum = self.layerNum,callFun = btnClick,anchorCcp = ccp(0.5,0.5),tag = 1})
    local tz_cost = G_addItem(tz_node,self.layerNum,ccp(22,68),50,tz_rd,{isNoBg = true,anchorCcp = ccp(0.5,0.5)})
    local tz_proLb = G_addLb(tz_node, ccp(78, 66),"",16,{anchorCcp = ccp(0.5,0.5)})
    local tz_add = G_addSp(tz_node,ccp(140,67),"newUI_plusBtn.png",{layerNum = self.layerNum,callFun = addClick,anchorCcp = ccp(0.5,0.5),tag = 1})
    local tz_lb = G_addWrapLb(tz_btn, getCenterPoint(tz_btn),getlocal("ac_ddp_lb_btn1"),22,G_SW, {anchorCcp=ccp(0.5,0.5), lbType="center", childNum=1})

    self.bottomArr[1] = {btn = tz_btn,node = tz_node, pos = ccp(360,G_SH - 950), cost = tz_cost, add = tz_add, proLb = tz_proLb, btnlb = tz_lb}
    self.bottomArr[2] = {btn = ct_btn,node = ct_node, pos = ccp(123,G_SH - 950), cost = ct_cost, add = ct_add, proLb = ct_proLb, btnlb = ct_lb}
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

        require "luascript/script/game/scene/gamedialog/activityAndNote/acDdpRewardSD"
        local td = acDdpRewardSD:new()
        local initData = {
            layerNum = self.layerNum + 10,
            titleStr = getlocal("ac_ryml_tab1"),
            noTouch = true,
            type = "ddp",
            dataTb = {
                reward = acDdpVoApi:getPreRewardData(),
                titleStrTab = {getlocal("ac_ddp_result_title2"), getlocal("ac_ddp_result_title3")},
            }
        }
        td:init(initData)
    end
    local btnPreview = G_addBtn(self.bottomNodeLayer, self.layerNum, ccp(G_SW-40,G_SH- 920), nil, "adj_icon_rewardPreview.png", "adj_icon_rewardPreview.png", showRFunc, {anchorCcp=ccp(0.5, 0.5), childNum=5, touchNum=7})

    --重玩按钮
    local function changeFunc()
        if G_checkClickEnable()==false then
            do
                return
            end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)
        local callback = function()
            self:checkOver(true)    --结束本局
        end
        smallDialog:showSureAndCancle("PanelHeaderPopup.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),callback,getlocal("dialog_title_prompt"),getlocal("ac_ddp_tips4",{}),nil,self.layerNum+10)
    end
    local btnChange = G_addBtn(self.bottomNodeLayer, self.layerNum, ccp(45,G_SH- 920), nil, "acYlc_refreshBtn.png", "acYlc_refreshBtn.png", changeFunc, {anchorCcp=ccp(0.5, 0.5), childNum=5, touchNum=7})
    self.btnChange = btnChange
end

function acDdpTab1:refreshBottomNode()
    local able = acDdpVoApi:getDdpState()
    for k, v in pairs(self.bottomArr) do
        local state = acDdpVoApi:checkRollIsFree(k)
        v.cost:setVisible(not state)
        v.add:setVisible(not state)
        v.proLb:setVisible(true)
        v.node:setPosition(v.pos)
        local bimg = ""
        local csc = state and 0 or 0.5
        local asc = state and 0 or 1
        v.cost:setScale(csc)
        v.add:setScale(asc)
        local str,pstr,btnImg
        if k == 1 then
            btnImg = state and "newUI_btn6.png" or  "newUI_btn4.png"
            str = able and getlocal("ac_ddp_lb_btn1_2") or getlocal("ac_ddp_lb_btn1_1")
        else
            btnImg = state and "newUI_btn6.png" or  "newUI_btn5.png"
            str = getlocal("ac_ddp_lb_btn2_1")
        end
        v.btnlb:setString(str)

        local cur,max = acDdpVoApi:getNeedPropNum(k)
        v.proLb:setString(cur.."/"..max)
        if state then
            local num = k == 1 and self.vo.free1 or self.vo.free2
            pstr = getlocal("ac_ddp_lb_btn_free" ..k,{num})
            v.proLb:setString(pstr)
        end
        if k == 2 then
            v.node:setVisible(able)
            local x = able and v.pos.x or 99999
            v.node:setPositionX(x)
        end
        
        if k == 1 and able then      --结束本轮时 不用展示道具
            v.cost:setVisible(not able)
            v.add:setVisible(not able)
            v.proLb:setVisible(not able)
            local csc = able and 0 or 0.5
            local asc = able and 0 or 1
            v.cost:setScale(csc)
            v.add:setScale(asc)
            btnImg = "newUI_btn4.png"
        end
        G_changeSprite(v.btn,btnImg)
    end
    if not able then
        self.bottomArr[1].node:setPositionX(G_SW / 2 - 78)
    end
    self.btnChange:setVisible(self.vo.r > 1)
end

function acDdpTab1:typeClickBack(tag)
    if not self.isClick then
        return 
    end
    if tag == 14 then
        return 
    end
    base:addTimeOutEvent(self)
    local state = acDdpVoApi:checkTypeState(tag)
    if state ~= 2 then
        return 
    end
    local function rollFucn(fn,data)
        local ret,sData=base:checkServerData(data)
        if ret==true and sData.data.ddp then
            if sData.data.ddp then
                self.locked = {}
                local isGuide,idx = acDdpVoApi:isGuide()
                if isGuide then
                    otherGuideMgr:toNextStep()
                end
                local back = function()
                    if sData.data.ddp.reward then
                        FormatItem2(sData.data.ddp.reward, true, true)
                    end
                    acDdpVoApi:updateData(sData.data.ddp)
                    self.isClick = true
                    self:refreshMidNode(true)
                    self:checkOver()
                    self:refreshBottomNode()
                end
                self:refreshSzMove(tag,back)
            end
        else
            self.isClick = true
        end
    end
    self.isClick = false
    socketHelper:ddp_select(tag,rollFucn)
end

function acDdpTab1:resetSzPos()

end

function acDdpTab1:cardClickBack(tag)
    local isGuide,idx = acDdpVoApi:isGuide()
    if isGuide and idx == 1 then
        otherGuideMgr:toNextStep(203)
    end
    local function removeValueFromArray(arr, value)
        local result = {}
        for _, v in ipairs(arr) do
            if v ~= value then
                table.insert(result, v)
            end
        end
        return result
    end
    local type = nil
    if G_table_contains(self.locked,tag) then
        self.locked = removeValueFromArray(self.locked,tag)
        type = 2
    else
        if SizeOfTable(self.locked) >= 4 then
            G_showTipsDialog(getlocal("ac_ddp_tips1"))
            return
        end
        table.insert(self.locked,tag)
        type = 1
    end
    for key, value in pairs(self.midArr) do
        value.lock:setVisible(G_table_contains(self.locked,key))
    end
    if type then
        self:clickAni(tag,type)
    end
end

function acDdpTab1:btnClickBack(tag)
   
    if not self.isClick then
        return 
    end
    base:addTimeOutEvent(self)
    local function rollFucn(fn,data)
        local ret,sData=base:checkServerData(data)
        if ret==true and sData.data.ddp then
            if sData.data.ddp then
                acDdpVoApi:updateData(sData.data.ddp)
                if sData.data.ddp.reward then
                    FormatItem2(sData.data.ddp.reward, true, true)
                end
                local isGuide,idx = acDdpVoApi:isGuide()
                if isGuide and idx == 1 or idx == 2 then
                    otherGuideMgr:toNextStep()
                end
                self:refreshBottomNode()
                if sData.cmd == "active.ddp.roll" or sData.cmd == "active.ddp.reset" or sData.cmd == "active.ddp.guide" then
                    self:refreshMidNode()   --刷新筛子数据
                    self:refreshSz()        --播放筛子动画
                else
                    self.locked = {}
                    self.isClick = true
                    self:refreshMidNode()
                    self:checkOver()
                end
            end
        else
            self.isClick = true
        end
    end

    local state = acDdpVoApi:checkRollIsFree(tag)
    local cur,max = acDdpVoApi:getNeedPropNum(tag)
    local noSelect = acDdpVoApi:getDdpState()
    if tag == 1 then        --1投掷 2重投
        if noSelect then        --结束本轮
            local isGuide,idx = acDdpVoApi:isGuide()
            if isGuide then
                return
            end
            self.isClick = false
            socketHelper:ddp_endround(rollFucn)
            return
        end
        if state then
        else
            if cur<max then
                G_showTipsDialog(getlocal("ac_wxtm_lb3"))
                return 
            end
        end
        self.isClick = false
        local isGuide,idx = acDdpVoApi:isGuide()
        if isGuide and idx == 0 then
             socketHelper:ddp_guide(1,rollFucn)
        else
            socketHelper:ddp_roll(nil,rollFucn)
        end
    else
        if not noSelect then
            G_showTipsDialog(getlocal("ac_ddp_tips3"))
            return
        end
        if state then
        else
            if cur<max then
                G_showTipsDialog(getlocal("ac_wxtm_lb3"))
                return 
            end
        end
        self.isClick = false
        local isGuide,idx = acDdpVoApi:isGuide()
        if isGuide and idx == 1 then
             socketHelper:ddp_guide(2,rollFucn)
        else
            socketHelper:ddp_reset(self.locked,rollFucn)
        end
    end
end

function acDdpTab1:addClickBack(tag)
   if tag == 1 then
        self:showPropBuy()
   else --获取途径
        require "luascript/script/game/scene/gamedialog/activityAndNote/acFhjtbGetDiceSD"
        local wayTb = G_clone(acDdpVoApi:getAcCfg("way"))
        table.insert(wayTb,1,"ddpGold")

        local td = acFhjtbGetDiceSD:new()
        local function closeCallBack()
            self:refreshBottomNode()
        end
        local params = {closeCallBack = closeCallBack,layerNum = self.layerNum+1, titleStr = getlocal("tactical_getWay"), width = 540, height = 730, dataTb={acType="ddp", wayTb=wayTb, noTouch=true}}
        td:init(params)
   end
end

-- 购买道具弹板
function acDdpTab1:showPropBuy()
    local ownNum = playerVoApi:getGems()
    local price = acDdpVoApi:getAcCfg("price")

    -- 当日剩余购买次数大于零才能用钻石买
    local curBuyNum, buyLimit = acDdpVoApi:getPropBuyNum()
    if curBuyNum >= buyLimit then -- 购买次数达到上限
        G_showTipsDialog(getlocal("ac_cskf_todayBuyLimit"))
        do return end
    elseif ownNum < price then
        G_checkGem(price,"",self.layerNum+1)
        do return end
    end

    local leftN = math.max(0, buyLimit - curBuyNum)
    local cost = {u={gem=1}}
    local costFormat = FormatItem(cost)[1]
    local gainFormat = FormatItem(acDdpVoApi:getAcCfg("Pitem"), nil, true)[1]
    local selectMax = math.min(leftN, math.floor(ownNum/price))

    local function refreshFunc() -- 刷新道具拥有数量
        -- self:updateUI()
        G_showTipsDialog(getlocal("vip_tequanlibao_goumai_success"))
        self:refreshBottomNode()
    end

    local function selectCallBack(selectNum)
        local function buyFunc()
            acDdpVoApi:buyProp(selectNum, refreshFunc)
        end

        local tipStr = getlocal("acYcy_buyGiftPrompt", {price*selectNum, selectNum, gainFormat.name})
        G_checkGem(price*selectNum,tipStr,self.layerNum+1, buyFunc)
    end

    require "luascript/script/game/scene/gamedialog/activityAndNote/acCskfExchangeSD"
    local td = acCskfExchangeSD:new(selectCallBack, costFormat, gainFormat, price)
    local params = {layerNum = self.layerNum+1, titleStr = getlocal("ac_cskf_dailyBuy"), width = 540, height = 512, noTouch = true, selectMax=selectMax, maxCanBuyNum=leftN, cfgLimitNum=buyLimit, exchangeType="cskf", dataTb={}}
    params.btnStr = getlocal("buy")
	td:init(params)
end

function acDdpTab1:updateUI()
    self:refreshTopNode()
    -- self:refreshMidNode()
    -- self:refreshBottomNode()
    local isGuide,idx = acDdpVoApi:isGuide()
    if isGuide then
        local guidxArr = {[0] = 200,[1] = 202,[2] = 204}
        otherGuideMgr:showGuide(guidxArr[idx])
    end
end

function acDdpTab1:checkOver(able)
    local isQM = acDdpVoApi:isQM()
    if acDdpVoApi:checkOver() or able then
        local endFunc = function()
            local function realSwitchSubTab(fn,data)
                local ret,sData=base:checkServerData(data)
                if ret==true and sData.data.ddp then
                    if sData.data.ddp then
                        local params = {
                            layerNum = self.layerNum + 1,
                            score = self.vo.p - self.vo.epoint,
                            epoint = self.vo.epoint,
                            isQM = isQM,
                            dataTb = {},
                            closeCallBack = function ()
                            end
                        }
                        acDdpVoApi:showResultDialog(params)
                        acDdpVoApi:updateData(sData.data.ddp)
                        self.vo.ddpR = {}   --后端没返 手动重置一下
                        self.vo.r = 1       --后端没返 手动重置一下
                        self.locked = {}
                        self:refreshMidNode()
                        self:refreshBottomNode()
                        self:updateUI()
                    end
                end
            end
            socketHelper:ddp_finish(realSwitchSubTab)
        end
        G_addOneEff(self.bgLayer,ccp(G_SW /2,G_SH - 480), 10, "ac_ddp_eff_qp_", {scale = 2,callBack = endFunc,childNum = 10,isOne = true,blendInfo={GL_SRC_ALPHA,GL_ONE},anchorCcp=ccp(0.5,0.5)})
        if isQM then
            G_addOneEff(self.bgLayer,ccp(G_SW /2,G_SH - 747), 10, "ac_ddp_eff_lc_", {childNum = 10,isOne = true,blendInfo={GL_SRC_ALPHA,GL_ONE},anchorCcp=ccp(0.5,0.5)})
        end
    else
        self:updateUI()
    end
end

function acDdpTab1:showSzMove(sz,node,key,callback)
    local posA = node:convertToWorldSpaceAR(ccp(0, 0))
    local Pos2 = sz:getParent():convertToNodeSpace(posA)
    local pos3 = ccp(Pos2.x, Pos2.y)
    local moveTo1 = CCMoveTo:create(0.5,pos3)
    local call = CCCallFunc:create(function() 
        sz:setVisible(false)
        if key >= 5 and callback then
            callback()
        end 
    end)
    local seq0=G_getActionSequence({moveTo1,call})
    sz:runAction(seq0)

    local scaleTo=CCScaleTo:create(0.4,0.52)
    local delay = CCDelayTime:create(0.4)
    local carray=CCArray:create()
    carray:addObject(scaleTo)
    carray:addObject(delay)
    local spawn1=CCSpawn:create(carray)

    local fadeIn=CCFadeOut:create(0.1)
    local scaleTo2=CCScaleTo:create(0.1,0.4)
    local carray2=CCArray:create()
    carray2:addObject(fadeIn)
    carray2:addObject(scaleTo2)
    local spawn2=CCSpawn:create(carray2)
    local seq=G_getActionSequence({spawn1,spawn2})
    sz:runAction(seq)
end

function acDdpTab1:showSzAni(node,icon,key)
    node:setVisible(true)
    icon:setVisible(false)
    local bale = false
    if key >= SizeOfTable(self.midArr) - SizeOfTable(self.locked) then  
        bale = true
    end
    local delay = key * 0.3 - 0.3
    local ac1 = CCDelayTime:create(delay)
    local ac2 = CCCallFunc:create(function()
        G_addOneEff(node, getCenterPoint(node), 10, "ac_ddp_eff_sz_", {isOne = true,blendInfo={GL_SRC_ALPHA,GL_ONE},anchorCcp=ccp(0.5,0.5)})
        
        G_DelayTime(self.bgLayer,function () 
            self:showFadeIn(icon,0.3,function ()
                if bale then    --刷新界面
                    self:updateUI()
                    self.isClick = true
                end
            end)
        end, 0.5)
    end)
    local seq = G_getActionSequence({ac1,ac2})
	self.bgLayer:runAction(seq)	
end

function acDdpTab1:showFadeIn(node,time,call)
    node:setVisible(true)
    node:setOpacity(0)
    local time = time or 0.3
    local fadeIn=CCFadeIn:create(time)
    local callBack = CCCallFunc:create(call)
    local seq = G_getActionSequence({fadeIn,callBack})
    node:runAction(seq)
end

function acDdpTab1:dispose()
    self.typeArr = nil
    self.bonus = nil
    self.midArr = nil
    self.bottomArr = nil
    if self.bgLayer then
        self.bgLayer:stopAllActions()
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer = nil
    end
end

function acDdpTab1:clickAni(tag,type)
    local icon = self.midArr[tag].icon
    local scale1,scale2,scale3
    if type == 1 then
       scale1 = CCScaleTo:create(0.06,0.75)
       scale2 = CCScaleTo:create(0.07,1.2)
       scale3 = CCScaleTo:create(0.2,1.1)
    else
        scale1 = CCScaleTo:create(0.13,1.3)
        scale2 = CCScaleTo:create(0.07,0.7)
        scale3 = CCScaleTo:create(0.06,1)
    end
    local seq = G_getActionSequence({scale1,scale2,scale3})
    icon:runAction(seq)
end

function acDdpTab1:timeOutCallBack()
    self.isClick=true
    base:removeTimeOutEvent(self)
end

