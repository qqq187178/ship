acFshhResultDialog=newSmallDialog:new()

function acFshhResultDialog:new()
	local nc={}
	setmetatable(nc,self)
	self.__index=self
    nc.bkg = "BlackBg.png"
    nc.bkgRect = CCRectMake(2,2,2,2)
    nc.dialogWidth = G_SW
    nc.dialogHeight = G_SH
	return nc
end

function acFshhResultDialog:initOtherParams(params)
    self.ship = params.ship
end

function acFshhResultDialog:initContent()
    self.aniSpArr = {}
    self.bgLayer:setOpacity(100)
    self.closeBtnItem:setVisible(false)
    self.bgLayer:setTouchPriority(- (self.layerNum - 1) * 20 - 1)

    if self.panelLineBg then
        self.panelLineBg:setVisible(false)
    end

    local vo = acFshhVoApi:getAcVo()
    self.vo = vo
    local reawrdLayer = CCLayer:create()
    reawrdLayer:setContentSize(CCSizeMake(G_SW,G_SH))
    self.bgLayer:addChild(reawrdLayer,2)
    self.reawrdLayer = reawrdLayer

    local title1 = G_addScale9Sp(self.bgLayer,ccp(G_SW / 2,G_SH - 240),"ac_ftyx_draw_title.png",CCRect(320, 60, 1, 1), CCSizeMake(G_SW, 301),{anchorCcp = ccp(0.5,1)})
    local title2 = G_addScale9Sp(self.bgLayer,ccp(G_SW / 2,G_getPy(title1) - G_getH(title1) + 11),"ac_ftyx_draw_title.png",CCRect(320, 60, 1, 1), CCSizeMake(G_SW,210),{anchorCcp = ccp(0.5,1)})
    self.title1 = title1
    local mh = 1136
    local posCfg = {
       {pos1 = ccp(10,G_SH - (mh - 732)),pos2 = ccp(218.,52.5)}, 
       {pos1 = ccp(204,G_SH - (mh - 732)),pos2 = ccp(156,71.5)},
       {pos1 = ccp(393,G_SH - (mh - 732)),pos2 = ccp(129,106.5)},
       {pos1 = ccp(99,G_SH - (mh - 610)),pos2 = ccp(86,97.5)},
       {pos1 = ccp(318,G_SH - (mh - 610)),pos2 = ccp(68,133.5)},
    }
    
    local isPerfectKill = true
    local shipCfg = acFshhVoApi:getShipCfg()
    for key, value in pairs(vo.ship) do --vo.ship 要用vo.ship 展示结算
        local cfg = posCfg[key]
        local sCfg = shipCfg[key]
        local tzcfg = posCfg[value[1]]
        local state = acFshhVoApi:getShipState(key)
        local iconImg = shipCfg[key].hp == 200 and "ac_fshh_ship2.png" or "ac_fshh_ship1.png"
        local shipNode = G_addNode(reawrdLayer, cfg.pos1, {scale = 0.8,anchorCcp = ccp(0,0),size = CCSizeMake(264,154)})
        local shipIcon = G_addSp(shipNode,ccp(0,0),iconImg,{anchorCcp = ccp(0,0)})
        local shipTz =  G_addSp(shipNode,ccp(tzcfg.pos2.x,tzcfg.pos2.y),"ac_fshh_tz_" .. shipCfg[key].shipType .. ".png",{scale = 0.4,anchorCcp = ccp(0.5,0.5)})
        local getImg = "ac_fshh_gs.png"
        local getEff = "ac_fshh_eff_dh"
        if state == 3 then    --死亡的
            if sCfg.isCorrect == 1 then     --攻击正确的
                getImg = "ac_fshh_gs.png"
                getEff = "ac_fshh_eff_dh"
            else                            
                getImg = "ac_fshh_xs.png"   --攻击错误的
                getEff = "ac_fshh_eff_x"
            end
        else                   --没死和漏掉的
            if sCfg.isCorrect == 1 then     
                getImg = "ac_fshh_xs.png"   --攻击错误的
                getEff = "ac_fshh_eff_x"
            else      
                getImg = "ac_fshh_gs.png"
                getEff = "ac_fshh_eff_dh"
            end
        end
        --是否完美击杀
        if sCfg.isCorrect == 1 then             --是否完美击杀
            if state == 2 or state == 1 then    --有一个没死的就不算完美击杀
                isPerfectKill = false
            end
        end
        local ship_get = G_addSp(shipNode,ccp(71,52),getImg,{anchorCcp = ccp(0.5,0.5)})
        -- local ship_get_eff=G_addOneEff(shipNode, ccp(71,52), 10, getEff, {isOne = true,blendInfo={GL_SRC_ALPHA,GL_ONE},anchorCcp=ccp(0.5,0.5)})
        ship_get:setVisible(false)
        self:showNodeAni(shipNode,ship_get,key,getEff)
    end
    self.isPerfectKill = isPerfectKill
    local str = isPerfectKill and getlocal("ac_fshh_lp_title1_v" .. acFshhVoApi:getTextVer()) or getlocal("ac_fshh_result_title1_v" .. acFshhVoApi:getTextVer())
    local label1 = G_addLb(title1,ccp(G_getW(title1) / 2,G_getH(title1) - 18),str,22,{anchorCcp = ccp(0.5,1)})
    local label2 = G_addLb(title2,ccp(G_getW(title2) / 2,G_getH(title2) - 18),getlocal("ac_fshh_result_title2"),22,{anchorCcp = ccp(0.5,1)})
    local label2 = G_addLb(title2,ccp(G_getPx(label2),G_getPy(label2) - 38),getlocal("ac_fshh_result_title3",{vo.rw[1] or 0}),18,{anchorCcp = ccp(0.5,1)})

    if isPerfectKill then
        local title3 = G_addScale9Sp(self.bgLayer,ccp(G_SW / 2,G_getPy(title2) - G_getH(title2) + 11),"ac_ftyx_draw_title.png",CCRect(320, 60, 1, 1), CCSizeMake(G_SW, 210),{anchorCcp = ccp(0.5,1)})
        local label3 = G_addLb(title3,ccp(G_getW(title3) / 2,G_getH(title3) - 18),getlocal("ac_fshh_result_title4_v" .. acFshhVoApi:getTextVer()),22,{anchorCcp = ccp(0.5,1)})
        -- local eff_bg=G_addOneEff(title1, ccp(320,98), 10, "ac_fshh_eff_bg", {scaleX = 2,blendInfo={GL_SRC_ALPHA,GL_ONE_MINUS_SRC_ALPHA},anchorCcp=ccp(0.5,0.5)})
        -- local eff_wm=G_addOneEff(title1, ccp(320,281), 10, "ac_fshh_eff_wm", {isOne = true,blendInfo={GL_SRC_ALPHA,GL_ONE},anchorCcp=ccp(0.5,0.5)})
        if SizeOfTable(self.dataTb[2]) > 0 then
            self:showRewardList(title3,self.dataTb[2])
        end
    end
   
    self:showRewardList(title2,self.dataTb[1])
end

function acFshhResultDialog:showNodeAni(parent,node2,key,getEff)
    local delay = key * 0.2 - 0.2
    local ac1 = CCDelayTime:create(delay)
    local callFunc = CCCallFunc:create(function()
        G_addOneEff(parent, ccp(71,52), 10, getEff, {isOne = true,blendInfo={GL_SRC_ALPHA,GL_ONE},anchorCcp=ccp(0.5,0.5)})
    end)
    local ac2 = CCDelayTime:create(0.5)
    local callFunc2 = CCCallFunc:create(function()
        node2:setVisible(true)
        if key == 5 then
            if self.isPerfectKill then
                local eff_bg=G_addOneEff(self.title1, ccp(320,98), 10, "ac_fshh_eff_bg", {scaleX = 2,blendInfo={GL_SRC_ALPHA,GL_ONE_MINUS_SRC_ALPHA},anchorCcp=ccp(0.5,0.5)})
                local eff_wm=G_addOneEff(self.title1, ccp(320,281), 10, "ac_fshh_eff_wm", {isOne = true,blendInfo={GL_SRC_ALPHA,GL_ONE},anchorCcp=ccp(0.5,0.5)})
            end
        end
    end)
	local seq = G_getActionSequence({ac1,callFunc,ac2,callFunc2})
	self.bgLayer:runAction(seq)	
end

function acFshhResultDialog:showRewardList(parent,dataTb)
    local width = 80
    local offsetX = 115
    local midX = 27.5
    local midY = 25
    local mH = G_getH(parent)
    local x, y 
    for index, value in pairs(dataTb) do
        local icon,iconScale = G_getItemIcon(value,width,true,self.layerNum)
        icon:setTouchPriority(-(self.layerNum-1)*20-20)
        local j = index
        if index > 5 then
            j = index - 5
        end
        local yIndex = math.ceil(index / 5)
        x = (j - 1) * (width + midX) + offsetX
        -- y = G_SH - (yIndex - 1) * (width + midY) - offsetY
        y = mH - 130
        icon:setPosition(ccp(x,y))
        parent:addChild(icon)

        local numLb=GetTTFLabel("x"..FormatNumber(value.num),22/iconScale)
        numLb:setAnchorPoint(ccp(1,0))
        numLb:setTag(88)
        numLb:setPosition(icon:getContentSize().width-5,5)
        icon:addChild(numLb)

        if value.type == "p" then
            G_showPropDetail2(value.key,icon,nil,nil,self.layerNum + 1,88,0)
        end
    end
end



function acFshhResultDialog:dispose()
   
end




