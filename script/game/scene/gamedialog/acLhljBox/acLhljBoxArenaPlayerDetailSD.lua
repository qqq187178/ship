
-- 联合利剑 竞技场玩家装备信息弹板
acLhljBoxArenaPlayerDetailSD=newSmallDialog:new()

function acLhljBoxArenaPlayerDetailSD:new()
	local nc={}
	setmetatable(nc,self)
	self.__index=self
    nc.accessoryArr = {}
    nc.shipEquipArr = {}
    nc.shipAniArr = {}

	return nc
end

function acLhljBoxArenaPlayerDetailSD:disposeOther()
    G_rj("public/acLhlj/PVP/ac_lhlj_otherInfoBg.png")
end

function acLhljBoxArenaPlayerDetailSD:initOtherParams(params)
    if params.pdata then
        self.pdata = params.pdata
    end
end

function acLhljBoxArenaPlayerDetailSD:initContent()
    
    self.bgLayer:setOpacity(0)
    self.closeBtnItem:setVisible(false)
    if self.panelLineBg then
        self.panelLineBg:setVisible(false)
    end
    if self.titleBg then
        self.titleBg:setVisible(false)
    end

    -- 底图
    local bg = G_addSp_noPlist(self.bgLayer, "public/acLhlj/PVP/ac_lhlj_otherInfoBg.png", ccp(G_SW /2,G_SH/2), {anchorCcp=ccp(0.5,0.5), childNum=1})
    local bgW, bgH = G_getW(bg), G_getH(bg)
    self.bgW = bgW
    self.bgH = bgH
    self.panelBg = bg

    -- 标题、关闭按钮
    local titleBg = G_addScale9Sp(bg, ccp(bgW/2+2,G_getH(bg) + 5), "ac_lhlj_detail_tbg.png", CCRect(110, 20, 2, 2), CCSizeMake(616, 40), {anchorCcp=ccp(0.5, 1)})
    local tlb = G_addWrapLb(titleBg,getCenterPoint(titleBg),getlocal("ac_qsjc_rank_playerInfo"),G_getLS(22,20),G_getW(titleBg), {fColor = ccc3(37,57,64),anchorCcp=ccp(0.5,0.5), lbType="center"})

    local closeFunc = function()
        self:close()
    end

    G_addSp(titleBg,ccp(G_getW(titleBg) - 14,G_getH(titleBg) - 4),"ac_lhlj_close1.png",{callFun = closeFunc,layerNum = self.layerNum ,anchorCcp=ccp(1,1)})
    
    -- 玩家数据
    local lhljBox = self.pdata.lhljBox
    self.lhljBoxData = lhljBox.lhljBox
    local playerNameStr = lhljBox.player.name or ""
    local powerValue = 0
    local zoneIdStr = lhljBox.player.zoneIdStr or ""

    -- 头像、等级、名字、竞技积分
    local headId, headFrameId = lhljBox.player.pic or headCfg.default, lhljBox.player.bpic or headFrameCfg.default
    if lhljBox.pic then
        headId = lhljBox.pic
    end
    if lhljBox.bpic then
        headFrameId = lhljBox.bpic
    end
 
    local size = 85
    local params = {}
    params.posX = 15+size/2
    params.posY = G_getH(bg)-40-size/2
    params.headWidth = size
    params.parent = bg
    params.pic = headId
    params.border = headFrameId
    params.add = ""
    local photoSp = G_addPhotoCommon(params, true, 1)

    local nameBg = G_addSp(bg, ccp(photoSp:getPositionX()+size/2, photoSp:getPositionY()+size/2), "ac_lhlj_name_bg.png", {anchorCcp=ccp(0,1)})
    -- local zlBg = G_addSp(photoSp, ccp(G_getW(photoSp),0), "ac_lhlj_zld.png", {anchorCcp=ccp(0,0)})
    -- local powerSp = G_addSp(zlBg, ccp(16, G_getH(zlBg) / 2), "ac_lhlj_zl.png", {anchorCcp=ccp(0.5,0.5)})
    -- local powerLb = G_addBMLb(zlBg,ccp(G_getPx(zl_icon) + G_getW(zl_icon) / 2 -2, G_getH(zlBg) / 2),powerValue, G_LhljShipNumFontSrc, 16, {tag = 88,anchorCcp = ccp(0, 0.5)})
    
    local name = G_addWrapLb(nameBg, ccp(20, G_getH(nameBg) - 16), playerNameStr,G_getLS(22,22), 200, {fColor = ccc3(37,57,64),anchorCcp=ccp(0,1), lbType="left"})

    local playerLv = self.lhljBoxData.level
    local l_bg = G_addSp(bg, ccp(photoSp:getPositionX()+size/2, photoSp:getPositionY()-size/2), "ac_lhlj_info_f.png", {anchorCcp=ccp(1,0)})
    local lv_lb = G_addLb(l_bg, ccp(G_getW(l_bg) -  5, G_getH(l_bg) / 2),playerLv,16,{anchorCcp = ccp(1,0.5)})
    
    local scoreSp = G_addSp(bg, ccp(bgW-105, bgH-60), acLhljBoxVoApi:getPvpScorePic(), {anchorCcp = Anchor.MiddleCenter})
    local scoreLb = G_addLb(bg, ccp(G_getPx(scoreSp) + G_getW(scoreSp, true)/2 + 3, G_getPy(scoreSp)), lhljBox.point, G_getLS(20, 18), {anchorCcp = Anchor.MiddleLeft})

    -- 区服
    if zoneIdStr and zoneIdStr ~= "" then
        local zoneBg = G_addSp(bg, ccp(photoSp:getPositionX()+size/2+2, nameBg:getPositionY()-G_getH(nameBg)+5), "ac_lhlj_zld.png", {anchorCcp=ccp(0, 1)})
        G_addLb(zoneBg, ccp(18, G_getH(zoneBg)/2), zoneIdStr, 16, {anchorCcp = Anchor.MiddleLeft, fColor = ccc3(255,255,255)})
    end

    -- 装备信息
    self:initShipListAni()
    self:initEquipLayer()
    -- -- 属性详情
    -- local btnY = 429
    -- local function showAttFunc()
    --     if G_checkClickEnable() == false then
    --         do
    --             return
    --         end
    --     end
    --     PlayEffect(audioCfg.mouseClick)

        
    -- end

    -- local btnAttr = G_addBtn(bg, self.layerNum, ccp(bgW/2, btnY), "", "ac_lhlj_btn_blue.png", "ac_lhlj_btn_blue.png", showAttFunc, {anchorCcp=ccp(0.5, 0.5), childNum=2, touchNum=5})
    -- local pkTextLb = G_addLb(bg, ccp(bgW/2, btnY), getlocal("planeRefit_attributeDetails"), G_getLS(22, 20), {anchorCcp = Anchor.MiddleCenter, childNum=6, fColor = ccc3(37,57,64), bold=true})
end

function acLhljBoxArenaPlayerDetailSD:initEquipLayer()
    if self.equipLayer and  G_isNull(self.equipLayer) == false then
        self.equipLayer:removeFromParentAndCleanup(true)
        self.equipLayer = nil
    end

    self.equipLayer = CCLayer:create()
    self.equipLayer:setAnchorPoint(ccp(0,0))
    self.equipLayer:setPosition(0, 0)
    self.panelBg:addChild(self.equipLayer, 2)

    local top = G_addSp(self.equipLayer,ccp(G_SW / 2, 380),"ac_lhlj_mid_top.png",{anchorCcp = ccp(0.5,1), childNum=1})
    local bottom = G_addSp(self.equipLayer,ccp(G_SW / 2, 181),"ac_lhlj_mid_bottom.png",{anchorCcp = ccp(0.5,1), childNum=0})

    --打开军港详情编辑阵型
    local editShip = function(t1,t2,tag)
    end

    --装备列表
    local equipYTb = {168, 248, 287, 287, 248, 168, 327, 208}
    local equipCfg = acLhljBoxCfg.equipCfg 
    for k,v in pairs(equipCfg) do
        local size = v.isHM and CCSizeMake(311, 77) or CCSizeMake(154, 77)
        local node = G_addNode(self.equipLayer,ccp(v.pos.x, equipYTb[k]),{size = size, anchorCcp = ccp(0.5,0.5), childNum=2})
        local eq_bg = G_addSp(node,getCenterPoint(node),v.unLockImg,{tag = tonumber(k),layerNum = self.layerNum,callFun = editShip,anchorCcp = ccp(0.5,0.5)})
        local px = v.isFlipX and 3 or 19
        local pk = k > 6 and 1 or k 
        G_addSp(node,ccp(px, G_getH(node)),"ac_lhlj_ship_num" .. pk .. ".png",{scaleX = k > 6 and 0 or 1,tag = tonumber(k),layerNum = self.layerNum,callFun = nil,anchorCcp = ccp(0,1)})
        local ship_icon = G_addSp(node,ccp(G_getW(node) / 2,G_getH(node) /2),"crazyship_equip_a01.png",{tag = tonumber(k),anchorCcp = ccp(0.5,0.5)})
        ship_icon:setScale(v.isHM and 0.7 or 1)
        local lx = v.isHM and 18 or (v.isFlipX and 23 or 8)       
        local level_lb = G_addBMLb(node,ccp(G_getW(node) - lx,1),88, G_LhljShipNumFontSrc, 18, {tag = 88,anchorCcp = ccp(1, 0),zorder = 9})
        
        local selImg = v.isHM and "ac_lhlj_hm_sel.png"  or "ac_lhlj_hm_ship_sel.png"
        local select = G_addSp(node,getCenterPoint(node),selImg,{flipX = v.isFlipX,anchorCcp = ccp(0.5,0.5)})
        select:setVisible(false)
        ship_icon:setVisible(false)

        self.shipEquipArr[k] = {sel = select,icon = ship_icon,eq_bg = eq_bg,lv_lb = level_lb}
        self:refreshOneShip(k)
    end

    local clickAccessory = function (t1,t2,tag)
    end

    --配件列表
    local accYTb = {65, 65, 104, 104, 104, 104, 65, 65}
    local accessoryCfg = acLhljBoxCfg.accessoryCfg 
    for k,v in pairs(accessoryCfg) do
        local size = v.eqBgType == 1 and CCSizeMake(84, 77) or CCSizeMake(68, 77)
        local node = G_addNode(self.equipLayer,ccp(v.pos.x, accYTb[k]),{size = size, anchorCcp = ccp(0.5,0.5), childNum=2})
        local eq_bg = G_addSp(node,getCenterPoint(node),v.unLockImg,{tag = tonumber(k),layerNum = self.layerNum,callFun = clickAccessory,anchorCcp = ccp(0.5,0.5)})
        local lx = v.isFlipX and 23 or 2
        -- local level_lb = G_addLb(node,ccp(G_getW(node) - lx,0),"lv.15",G_getLS(18,18),{bold = true,anchorCcp = ccp(1,0)}) 
        
        local level_lb = G_addBMLb(node,ccp(G_getW(node) - lx,2),88, G_LhljShipNumFontSrc, 18, {scale = 0.7,tag = 88,anchorCcp = ccp(1, 0),zorder = 9})
        
        local pj_icon = G_addSp(node,ccp(G_getW(node) / 2,G_getH(node) /2 + 10),v.unLockImg,{scale = 0.45,tag = tonumber(k),anchorCcp = ccp(0.5,0.5)})
        self.accessoryArr[k] = {icon = pj_icon,eq_bg = eq_bg,lv_lb = level_lb}
        self:refreshOneAccessory(k,v)
    end
end 

function acLhljBoxArenaPlayerDetailSD:refreshOneShip(index)
    if not index then return end
    local value = self.shipEquipArr[index]
    local data = self.lhljBoxData.used["s" ..index]
    if index == 7 then
        local wingData = self.lhljBoxData.wing
        local showLv = acLhljBoxVoApi:getAirshipLevel(wingData[2] or 0)
        value.lv_lb:setVisible(true)
        value.lv_lb:setString(showLv)
        value.icon:setVisible(true)
        G_changeSprite(value.icon, acLhljBoxVoApi:getPlaneUiById(wingData[4] or 1))
        G_changeSprite(value.eq_bg,"ac_lhlj_ship_bg" ..math.max(wingData[1], 1) .. ".png")
        return
    elseif index == 8 then
        data = self.lhljBoxData.used["ac"]
    end
    local cfg = acLhljBoxCfg.equipCfg[index]
    value.icon:setVisible(data and true or false)
    if data then
        value.eq_bg:setFlipX(cfg.isFlipX)
        value.lv_lb:setString(data[3] or 0)
        G_changeSprite(value.icon,acLhljBoxVoApi:getShipPic(data[1]))
        G_changeSprite(value.eq_bg,acLhljBoxVoApi:getEquipQuaityBg(index,data[1]))
    else
        -- value.sel:setFlipX(false)
        value.eq_bg:setFlipX(false)
        value.lv_lb:setString(0)
    end
    value.lv_lb:setVisible(data and true or false)
    value.sel:setFlipX(cfg.isFlipX)
    self:refreshOneShipAni(index)
end

--[1] 是装备名字 [2] 是等级 [3] 是品质 [4]是属性
function acLhljBoxArenaPlayerDetailSD:refreshOneAccessory(index)
    if not index then return end
    local value = self.accessoryArr[index]
    local data = self.lhljBoxData.used["e" ..index]
    local cfg = acLhljBoxCfg.accessoryCfg[index]
    value.icon:setVisible(data and true or false)
    -- value.eq_bg:setVisible(data and true or false)
    if data then
        value.eq_bg:setFlipX(cfg.isFlipX)
        value.lv_lb:setString("lv" .. data[2] or 0)
        G_changeSprite(value.icon,acLhljBoxVoApi:getEquipPic(data[1]))
        G_changeSprite(value.eq_bg,acLhljBoxVoApi:getPjQuaityBg(index,data[3]))
    else
        value.eq_bg:setFlipX(false)
        value.lv_lb:setString(0)
    end
    value.lv_lb:setVisible(data and true or false)
end 

function acLhljBoxArenaPlayerDetailSD:initShipListAni()
    if self.shipListLayer and  G_isNull(self.shipListLayer) == false then
        self.shipListLayer:removeFromParentAndCleanup(true)
        self.shipListLayer = nil
    end

    self.shipListLayer = CCLayer:create()
    self.shipListLayer:setAnchorPoint(ccp(0,0))
    self.shipListLayer:setPosition(0, 0)
    self.panelBg:addChild(self.shipListLayer)

    local shipAniCfg = acLhljBoxCfg.shipAniCfg 
    local aniYTb = {[1]=528, [2]=566, [3]=688, [4]=585, [5]=688, [6]=717, [8]=631}
    for k,v in pairs(shipAniCfg) do
        local sbPos = v.isHM and ccp(132,71) or ccp(105,48)
        local node = CCNode:create()
        node:setAnchorPoint(ccp(0, 0))
        node:setContentSize(CCSizeMake(154, 77))
        node:setPosition(ccp(v.pos.x + 30, aniYTb[k]-90))
        self.shipListLayer:addChild(node)
        local eff_ani=G_addOneEff(node, sbPos,10, "ac_lhlj_ship_cds_eff_", {scale = v.isHM and 1 or 0.5,blendInfo={GL_SRC_ALPHA,GL_ONE},anchorCcp=ccp(0.5,0.5)})
        local ship_icon = G_addSp(node,ccp(G_getW(node) / 2,G_getH(node) /2),"crazyship_equip_a01.png",{scale = v.isHM and 0.8 or 1,childNum = 1,tag = tonumber(k),anchorCcp = ccp(0.5,0.5)})
        self.shipAniArr[k] = {node = node,eff = eff_ani, icon = ship_icon}
        if not v.isHM then
            self:showShipMove(ship_icon,k * 0.15)
        else
            local xsh_ani=G_addOneEff(node,ccp(119,72),10, "ac_lhlj_ship_xsh_eff_", {scale = 1,blendInfo={GL_SRC_ALPHA,GL_ONE},anchorCcp=ccp(0.5,0.5)})
        end
    end
end

--原地位移
function acLhljBoxArenaPlayerDetailSD:showShipMove(sp,time)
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

    local delay = CCDelayTime:create(time)
    local seq = G_getActionSequence({delay,spawn1,spawn2})

    -- local seq=CCSequence:createWithTwoActions(spawn1,spawn2)
    sp:runAction(CCRepeatForever:create(seq))
end

function acLhljBoxArenaPlayerDetailSD:refreshOneShipAni(index)
    if not index then return end
    local value = self.shipAniArr[index]
    if not value then return end
    local data = self.lhljBoxData.used["s" ..index]
    local cfg = acLhljBoxCfg.shipAniCfg[index]
    if cfg.isHM then
        data = self.lhljBoxData.used["ac"]
    end
    value.node:setVisible(data and true or false)
    if data then
        G_changeSprite(value.icon,acLhljBoxVoApi:getShipPic(data[1]))
    end
end

