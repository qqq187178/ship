zjdmxMainDialog=commonDialog:new()
local ipadOffsetY = 160
function zjdmxMainDialog:new(layerNum)
    local nc={}
    setmetatable(nc,self)
    self.__index=self
    self.layerNum=layerNum
    self.accessoryArr = {}
    self.shipEquipArr = {}
    self.shipSp = nil
    self.isClick = true
    self.equipIndex = 1                        --记录船的数量
    self.zjdmxMainUiBtnCtrl = nil
    self.mainTankTime = G_getCurDeviceMillTime()
    base.pauseSync = true
    G_ap("public/sio/zjdmx")
    G_ap("public/sio/zjdmxEquip")
    G_ap("public/sio/zjdmx_ship")
    G_ap("public/acLhlj/acLhljBattleEff1")      --水波纹
    G_ap("public/crazytank/crazytank_imgs2", nil, true) --飞经验的特效
    G_ap("public/acLhlj/acLhljImage1")
    G_ap("public/acLhlj/acLhljDockEff")  
    G_ap("public/acLhlj/acLhljDockEff2")
    G_ap("public/poseidon/poseidonImage")
    -- G_ap("public/poseidon/poseidonBigImage")
    G_ap("public/sio/zjdmxFightUI")
    
    base:addNeedRefresh(self)
    return nc
end

function zjdmxMainDialog:dispose()
    G_rp("public/sio/zjdmx")
    G_rp("public/sio/zjdmxEquip")
    G_rp("public/sio/zjdmx_ship")
    G_rp("public/acLhlj/acLhljBattleEff1")
    G_rp("public/crazytank/crazytank_imgs2", nil, true) --飞经验的特效
    G_rp("public/acLhlj/acLhljImage1")
    G_rp("public/acLhlj/acLhljDockEff")  
    G_rp("public/acLhlj/acLhljDockEff2")
    G_rp("public/poseidon/poseidonImage")
    -- G_rp("public/poseidon/poseidonBigImage")
    G_rp("public/sio/zjdmxFightUI")
    base:removeFromNeedRefresh(self)

    if self.dialogListener then
        eventDispatcher:removeEventListener("zjdmx.message",self.dialogListener)
        self.dialogListener = nil
    end

    if self.zjdmxMainUiBtnCtrl and self.zjdmxMainUiBtnCtrl.dispose then
        self.zjdmxMainUiBtnCtrl:dispose()
        self.zjdmxMainUiBtnCtrl = nil
    end

    if self.propNode then
        self.propNode.ctrl:dispose()
    end
   
    if self.bgLayer then
        self.bgLayer:stopAllActions()
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer = nil
    end
end

--设置对话框里的tableView
function zjdmxMainDialog:initTableView()
    self.isExit = false

    if self.closeBtn then
        self.closeBtn:setVisible(false)
    end

    if self.closeBtnItem then
        self.closeBtnItem:setEnabled(false)
    end

    if self.titleLabel then
        self.titleLabel:setVisible(false)
    end
   
    self.cfg = zjdmxVoApi:getCfg()
    self.playerGrowCfg = zjdmxVoApi:getGrowCfg()

    --事件监听
    local function dialogListener(event,data)
        if G_checkCanRrefreshAfterRequest(self) then
            if data.type == "equip.use" or data.type == "equip.sale"then            --装备或者卖出
                self:setHideTreasureBoxSp()
                if data.type == "equip.use" then
                    self:refreshAllAccessory()
                end
                if not zjdmxVoApi:isHasLastLotteryEquip() then  
                    if zjdmxVoApi:isAutoLottery() then
                        self:doTreasureBoxLottery()
                    end
                end
                self:refreshTopView()
            elseif data.type == "equip.useShip" then    --上阵船
                self:refreshShip()
                self:refreshTopView()       --刷新战力
                --播放切换船的特效
                if data.index then
                    self:playChangeShipEff(data.index)
                end

            elseif data.type == "autolottery" then      --自动开箱
                self.auto = zjdmxVoApi:getTreasureBoxAutoLotterySettings()
                if not self:checkCanAutoLottery() then
                    do return end
                end
                local isAuto = zjdmxVoApi:isAutoLottery()   --如果在自动开箱
                if isAuto then
                    G_showTipsDialog(getlocal("crazytank_boxautolottery_tips"))
                    do return end
                end
                zjdmxVoApi:setAutoLotteryStatus(true)
                self:doTreasureBoxLottery()
            elseif data.type == "task.changed" then  
                self:refreshTaskNode()
                self:refreshBoxNumAndAutoLevel()
            elseif data.type == "box.upgrade" or data.type == "box.speed" then          --宝箱升级
                self:refreshBoxNumAndAutoLevel()
            elseif data.type == "close.equipView" then 
                self.isClick = true
            elseif data.type == "checkPoint.help" then -- 通过关卡
                self:initActivityBtnList()
            elseif data.type == "refreshOneShip" then -- 刷新船只
                self:refreshShip()
            end
        end
    end
    self.dialogListener=dialogListener
    eventDispatcher:addEventListener("zjdmx.message",self.dialogListener)


    local mainBkg = G_addSp_noPlist(self.bgLayer, "public/acLhlj/ac_lhlj_main_bg.jpg", ccp(G_SW / 2, G_SH), {anchorCcp=ccp(0.5, 1)})
    for i=1,4 do
        for j=1,6 do
            G_addOneEff(mainBkg, ccp(100+(i-1)*200, 100+(j-1)*200), 10, "zjdmx_fight_map_eff", {delay=0.1, anchorCcp=ccp(0.5,0.5), childNum=1, isOne=false,blendInfo={GL_SRC_ALPHA,GL_ONE}})        
        end
    end

    --船坞底图
    local cwy =  G_SH - 500
    G_addSp_noPlist(self.bgLayer, "public/acLhlj/ac_lhlj_cw_bg.png", ccp(G_SW / 2,G_isIPad(cwy + ipadOffsetY,cwy)), {anchorCcp=ccp(0.5, 1)})

    --道具列表
    local propNode = zjdmxVoApi:showPropListNode(self.layerNum + 1,self) 
    self.bgLayer:addChild(propNode,8)
    propNode:setPosition(ccp(G_SW - G_getW(propNode) - 90,G_SH - 50))
    self.propNode = propNode

    local returnFunc = function ( ... )
        zjdmxVoApi:setAutoLotteryStatus(false)
        base.pauseSync = false
        self.isExit = true
        self:close()
    end
    local exit = G_addSp(self.bgLayer,ccp(0,G_SH -100),"ac_lhlj_return.png",{clickWait = true,callFun = returnFunc,layerNum = self.layerNum,anchorCcp=ccp(0,1)})
    
    --刷新头像
    self:initHeadNode()

    --海里船
    self:initShip()

    --装备列表
    self:initEquipLayer()

   --初始化任务
    self:initTaskNode()

    --船坞动画
    self:initDockAniNode()

    --活动列表
    self:initActivityBtnList()
   
    local paramTb = {{},{},{},{},{},{},{zjdmxVoApi:getCfg().rankLimit}}
    G_addInfoBtn_zjdmx(self.top, self.layerNum, ccp(G_getW(self.top) - 15, G_getH(self.top)), 7, "zjdmx_info", {anchorCcp = ccp(1, 0), scale=1.2, paramTb=paramTb, fsize=G_getLS(20, 16)}) 
end 

function zjdmxMainDialog:initActivityBtnList()
    if self.zjdmxMainUiBtnCtrl==nil then
        require "luascript/script/game/scene/gamedialog/survivorIo/zjdmx/zjdmxMainUiBtnCtrl"
        self.zjdmxMainUiBtnCtrl = zjdmxMainUiBtnCtrl
    end
    self.zjdmxMainUiBtnCtrl:init(self.bgLayer, self.layerNum)
end

function zjdmxMainDialog:initShip()
    if self.shipListLayer and  G_isNull(self.shipListLayer) == false then
        self.shipListLayer:removeFromParentAndCleanup(true)
        self.shipListLayer = nil
    end

    self.shipListLayer = CCLayer:create()
    self.shipListLayer:setAnchorPoint(ccp(0,0))
    self.shipListLayer:setPosition(0, 0)
    self.bgLayer:addChild(self.shipListLayer)

    local sx,sy = 260 + 30,G_SH -306 + 30
    local node = G_addNode(self.shipListLayer,ccp(sx,sy),{size = CCSizeMake(154,77), anchorCcp = ccp(0,0)})
    -- self.shipAmiSp = G_addOneEff(node, ccp(110,53),10, "ac_lhlj_ship_cds_eff_", {scale = 1,blendInfo={GL_SRC_ALPHA,GL_ONE},anchorCcp=ccp(0.5,0.5)})
    self.shipSp = G_addSp(node,ccp(G_getW(node) / 2,G_getH(node) /2),"zjdmx_equip_a01.png",{scale = 1,childNum = 1,tag = tonumber(k),anchorCcp = ccp(0.5,0.5)})
    self.shipEquipNode = CCNode:create()
    self.shipSp:addChild(self.shipEquipNode)
    self:showShipMove(self.shipSp,8 * 0.15)
    self:showCloudMove()
    self:refreshShip()

    local addx,addy=60,-60
    G_addOneEff(self.shipListLayer, ccp(sx+addx, sy+addy), 10, "zjdmx_mainUi_water_a", {isblend=false, anchorCcp=ccp(0.5,0.5), delay=0.1, chilNum=0})
    G_addOneEff(self.shipListLayer, ccp(sx+115+addx, sy+263+addy), 10, "zjdmx_mainUi_water_b", {isblend=false, anchorCcp=ccp(0.5,0.5), delay=0.1, chilNum=0})
end

--刷新头像
function zjdmxMainDialog:initHeadNode()
    if self.headNode and  G_isNull(self.headNode) == false then
        self.headNode:removeFromParentAndCleanup(true)
        self.headNode = nil
    end
    local headWidth = 88
    local headNode = CCNode:create()
    headNode:setContentSize(CCSizeMake(headWidth,headWidth))
    headNode:setAnchorPoint(ccp(0,1))
    headNode:setPosition(ccp(10,G_SH - 10))
    self.headNode = headNode
    self.bgLayer:addChild(headNode,2)

    local pic2 = playerVoApi:getPicOther() or {} -- 自己的头像框、挂件信息
    local params = {}
    params.posX = headWidth / 2
    params.posY = headWidth / 2
    params.headWidth = headWidth
    params.parent = headNode
    params.pic = playerVoApi:getPic()
    params.border = pic2[1] or ""
    params.add = pic2[2] or ""
    local headBg ,photoSp = G_addPhotoCommon(params,true,2)

    -- local personPhotoName = playerVoApi:getPersonPhotoName()
    -- local photoSp = playerVoApi:GetPlayerBgIcon(personPhotoName, nil,"ac_lhlj_head_bg.png", 88,88, playerVoApi:getHfid())
    -- photoSp:setAnchorPoint(ccp(0,1))
    -- photoSp:setPosition(ccp(0,0))
    self.photoSp = photoSp
    -- self.headNode:addChild(photoSp)

    local nameBg = G_addSp(headNode, ccp(G_getW(photoSp,true),G_getH(photoSp,true) / 2), "ac_lhlj_name_bg.png", {anchorCcp=ccp(0,0.5)})
    local zl_icon = G_addSp(nameBg, ccp(17, G_getH(nameBg) - 30), "zjdmx_zl.png", {anchorCcp=ccp(0,0.5)})
    local zl_lb = G_addBMLb(nameBg,ccp(G_getPx(zl_icon) + G_getW(zl_icon) + 7, G_getPy(zl_icon)),88, G_LhljShipNumFontSrc, 22, {fColor = ccc3(37,57,64),tag = 88,anchorCcp = ccp(0, 0.5)})
    
    -- local name = G_addWrapLb(nameBg, ccp(20, G_getH(nameBg) - 16), playerVoApi:getPlayerName(),G_getLS(22,22), 200, {fColor = ccc3(37,57,64),anchorCcp=ccp(0,1), lbType="left"})
    self.powerLb = zl_lb

    --等级
    local l_bg = G_addSp(headNode, ccp(G_getW(photoSp,true,true),0), "ac_lhlj_info_f.png", {childNum = 5,anchorCcp=ccp(1,0)})
    local lv_lb = G_addLb(l_bg, ccp(G_getW(l_bg) -  5, G_getH(l_bg) / 2),'',16,{anchorCcp = ccp(1,0.5)})
    self.playerLv = lv_lb

    --进度条 
    local proW,porH = 100,6
    local pos = ccp(G_getPx(nameBg) + proW,G_getPy(nameBg) - G_getH(nameBg) / 2 - 1.5)
    local timerSprite,pro = AddProgramTimer(headNode,pos,10, 11, 100 .. "/" .. 100, "ac_lhlj_exp_pro1.png", "ac_lhlj_exp_pro2.png", 11)
    local ccprogress = headNode:getChildByTag(10)
    ccprogress = tolua.cast(ccprogress, "CCProgressTimer")
    ccprogress:setPercentage(80)
    self.exprogressTimer = ccprogress
    --经验
    local exp_lb = timerSprite:getChildByTag(11)
    exp_lb = tolua.cast(exp_lb, "CCLabelTTF")
    exp_lb:setFontSize(15)
    exp_lb:setAnchorPoint(ccp(0, 0.5))
    -- exp_lb:setColor(ccc3(140, 86, 15))
    exp_lb:setPosition(ccp(20,porH))
    self.exprogressLb = exp_lb

    self:refreshTopView()
end 



function zjdmxMainDialog:refreshTopView()
    local vo = zjdmxVoApi:getVo()
    if vo.level >= self.playerGrowCfg.maxlv then
        self.exprogressLb:setString(getlocal("donatePointMax"))
        self.exprogressTimer:setPercentage(100)
    else
        local curExp, needExp = vo.p7 or 0, self.playerGrowCfg.exp[vo.level + 1]
        self.exprogressLb:setString(string.format("%d/%d", curExp, needExp))
        self.exprogressTimer:setPercentage((curExp / needExp) * 100)
    end
  
    self.playerLv:setString(getlocal("fightLevel", {vo.level or 1}))
    local pow = zjdmxVoApi:getPower()
    self.powerLb:setString(pow)

end

function zjdmxMainDialog:initEquipLayer()
    if self.equipLayer and  G_isNull(self.equipLayer) == false then
        self.equipLayer:removeFromParentAndCleanup(true)
        self.equipLayer = nil
    end

    self.equipLayer = CCLayer:create()
    self.equipLayer:setAnchorPoint(ccp(0,0))
    self.equipLayer:setPosition(0, 0)
    self.bgLayer:addChild(self.equipLayer)

    local y1 = G_SH - 389
    local y2 = G_SH - 591

    local top = G_addSp(self.equipLayer,ccp(G_SW / 2,G_isIPad(y1 + ipadOffsetY,y1)-60),"zjdmx_mainUI_bkg.png",{anchorCcp = ccp(0.5,1)})
    self.top = top
    -- 带兵量
    local function showHMAtt()
        if G_checkClickEnable() == false then
            do return end
        else
            base.setWaitTime = G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)
        if not zjdmxVoApi:checkFuncOpen(6) then
            return
        end
        zjdmxVoApi:showHMAttInfoSD(self.layerNum+1)
    end
    local tNumBg = G_addSp(top,ccp(-6, G_getH(top)+36),"zjdmx_ship_infoBkg.png",{anchorCcp = ccp(0, 1), layerNum=self.layerNum, touchNum=3, callFun=showHMAtt})
    local tIcon = G_addSp(tNumBg,ccp(0, G_getH(tNumBg)*0.5),"zjdmx_ship_infoBtn.png",{anchorCcp = ccp(0, 0.5), noTouch=true})

    local clickAccessory = function (t1,t2,tag)
        local vo = zjdmxVoApi:getVo()
        local data = vo.used["e" ..tag]
        if not data then
            return
        end
        local params = {
            data = data,
            pos = tag,
        }
        zjdmxVoApi:showEquipDetailSD(self.layerNum,params)
    end

    --配件列表
    local accessoryCfg = zjdmxPosCfg.accessoryCfg 
    for k,v in pairs(accessoryCfg) do
        local y = G_SH - v.pos.y 
        local node = G_addNode(self.top,ccp(v.pos.x-6, v.pos.y-390),{zorder= 1,size = CCSizeMake(162, 84), anchorCcp = ccp(0.5,0.5)})
        local eq_bg = G_addSp(node,getCenterPoint(node),v.unLockImg,{clickWait = true,tag = tonumber(k),layerNum = self.layerNum,callFun = clickAccessory,anchorCcp = ccp(0.5,0.5)})
        -- local px = v.isFlipX and 3 or 19
        -- local pk = k > 6 and 1 or k 
        -- G_addSp(node,ccp(px, G_getH(node)),"zjdmx_ship_num" .. pk .. ".png",{clickWait = true,scaleX = k > 6 and 0 or 1,tag = tonumber(k),layerNum = self.layerNum,callFun = nil,anchorCcp = ccp(0,1)})

        local lx = v.isFlipX and 20 or 1
        -- G_addBMLb(node,ccp(lx,G_getH(node)),k, G_LhljShipNumFontSrc, 18, {anchorCcp = ccp(0, 1),zorder = 9})
        G_addSp(node,ccp(lx,G_getH(node)),"zjdmx_ship_num"..k..".png",{anchorCcp = ccp(0,1), childNum=9})
        local pj_icon = G_addSp(node,ccp(G_getW(node) / 2,G_getH(node) /2),"zjdmx_equip_a01.png",{tag = tonumber(k),anchorCcp = ccp(0.5,0.5), scale=0.5})
        local lx = v.isFlipX and 8 or 23
        local level_lb = G_addBMLb(node,ccp(G_getW(node) - lx,6),88, G_LhljShipNumFontSrc, 18, {tag = 88,anchorCcp = ccp(1, 0),zorder = 9})
        pj_icon:setVisible(false)

        self.accessoryArr[k] = {icon = pj_icon,eq_bg = eq_bg,lv_lb = level_lb}
        self:refreshOneAccessory(k)

        local isChange = zjdmxVoApi:getCfg().cSkin[k]==1
        if isChange==true then
            G_addSp(node,ccp(G_getW(node) - lx,G_getH(node)),"zjdmx_euqip_icon_zb.png",{anchorCcp = ccp(1,1), childNum=9})
        end
    end
end 

--[1] 是装备名字 [2] 是等级 [3] 是品质 [4]是属性
function zjdmxMainDialog:refreshShip()
    G_changeSprite(self.shipSp,"zjdmx_main_ship.png")
end

--刷新所有配件
function zjdmxMainDialog:refreshAllAccessory()
    self.shipEquipNode:removeAllChildrenWithCleanup(true)
    local accessoryCfg = zjdmxPosCfg.accessoryCfg 
    for k,v in pairs(accessoryCfg) do
        self:refreshOneAccessory(k)
    end
end


--[1] 是装备名字 [2] 是等级 [3] 是品质 [4]是属性
function zjdmxMainDialog:refreshOneAccessory(index)
    if not index then return end
    local vo = zjdmxVoApi:getVo()
    local value = self.accessoryArr[index]
    local data = vo.used["e" ..index]
    local cfg = zjdmxPosCfg.accessoryCfg[index]
    value.icon:setVisible(data and true or false)
    -- value.eq_bg:setVisible(data and true or false)
    if data then
        value.lv_lb:setString("lv" .. data[2] or 0)
        G_changeSprite(value.icon,zjdmxVoApi:getEquipPic(data[1]))
        G_changeSprite(value.eq_bg,zjdmxVoApi:getPjQuaityBg(data[3]))

        local isChange = zjdmxVoApi:getCfg().cSkin[index]==1
        if isChange==true then
            G_addSp(self.shipEquipNode,ccp(0,0),"zjdmx_main_ship_"..(zjdmxVoApi:getCfg().eqlsit2[data[1]].icon)..".png",{anchorCcp = ccp(0,0), childNum=index})
        end
    else
        value.lv_lb:setString(0)
        local isChange = zjdmxVoApi:getCfg().cSkin[index]==1
        if isChange==true then
            G_addSp(self.shipEquipNode,ccp(0,0),"zjdmx_main_ship_"..cfg.idxStr.."00.png",{anchorCcp = ccp(0,0), childNum=index})
        end
    end
    if index==7 then
        value.icon:setScale(0.7)
    end
    value.eq_bg:setFlipX(not cfg.isFlipX)
    value.lv_lb:setVisible(data and true or false)
end 

function zjdmxMainDialog:showChangeEquipNode()
    local vo = zjdmxVoApi:getVo()
    if self:isClosed() or self.isExit then
        do return end
    end
    if not zjdmxVoApi:isHasLastLotteryEquip() then  
        return 
    end
    local zolder = 6
    local changeEquipNode
    if vo.lastlottery[1].isShip then
        changeEquipNode = zjdmxVoApi:showAddShipNode(self.layerNum+1,self) 
    else
        changeEquipNode = zjdmxVoApi:showChangeEquipNode(self.layerNum+1,self) 
    end
    sceneGame:addChild(changeEquipNode,self.layerNum+1)
end 

--船坞动画
function zjdmxMainDialog:initDockAniNode()
    --330 910
    if self.dockAniLayer and  G_isNull(self.dockAniLayer) == false then
        self.dockAniLayer:removeFromParentAndCleanup(true)
        self.dockAniLayer = nil
    end
    local vo = zjdmxVoApi:getVo()
    self.dockAniLayer = CCLayer:create()
    self.dockAniLayer:setAnchorPoint(ccp(0,0))
    self.dockAniLayer:setPosition(0, 0)
    self.bgLayer:addChild(self.dockAniLayer)
    local dy = G_iphoneType_X and 330 or 226
    local dx = G_iphoneType_X and 338 or 330
    local bottom = G_addSp(self.dockAniLayer,ccp(330,dy),"ac_lhlj_dock_bottom.png",{anchorCcp = ccp(0.5,0.5)})
    local ship_sbw = G_addOneEff(bottom,ccp(170,130), 10, "ac_lhlj_battle_eff_sbw_", {childNum = 0,scaleX = 0.3,scaleY = 0.7,rotation = 65,delay = 0.15,isblend = true, blendInfo = {GL_SRC_ALPHA, GL_ONE_MINUS_SRC_ALPHA}})
    local ship = G_addSp(bottom,getCenterPoint(bottom),"ac_lhlj_dock_ship.png",{anchorCcp = ccp(0.5,0.5)})
    local top = G_addSp(self.dockAniLayer,ccp(G_getPx(bottom),G_getPy(bottom)),"ac_lhlj_dock_top.png",{anchorCcp = ccp(0.5,0.5)})
    self.ship = ship
    self.ship_sbw = ship_sbw
    self.ship:setVisible(false)
    self.ship_sbw:setVisible(false)
    --左上
    local zs = G_addSp(bottom,getCenterPoint(bottom),"ac_lhlj_dock_eff_zs1.png",{anchorCcp = ccp(0.5,0.5)})
    --宝箱机械臂
    local bxjxb = G_addSp(top,getCenterPoint(bottom),"ac_lhlj_dock_eff_bxjxb1.png",{anchorCcp = ccp(0.5,0.5)})
    --修理臂
    local xlb = G_addSp(bottom,getCenterPoint(top),"ac_lhlj_dock_eff_xlb1.png",{anchorCcp = ccp(0.5,0.5)})
    self.xlb = xlb

    --修理臂glow
    local xlbg = G_addSp(ship,getCenterPoint(top),"ac_lhlj_dock_eff_xlbg1.png",{anchorCcp = ccp(0.5,0.5)})
    self.xlbg = xlbg
    --变色
    self.sp_color = G_addSp(bottom,ccp(G_getW(bottom) / 2 - 30,G_getH(bottom) / 2 +  60),"ac_lhlj_opi1.png",{anchorCcp = ccp(0.5,0.5)})
    --特效节点
    self.treasureNode = G_addNode(top,ccp(G_getW(top) / 2 - 30,G_getH(bottom) / 2 - 4),{size = CCSizeMake(300,300),anchorCcp = ccp(0.5,0.5)})
   
    local zs_ac = G_getImageSequenceAnimate("ac_lhlj_dock_eff_zs",1,5,0.2)
    local zs_ac1 = G_getImageSequenceAnimate("ac_lhlj_dock_eff_zs",5,5,1.5)
    local zs_seq = G_getActionSequence({zs_ac,zs_ac1,zs_ac,zs_ac1})
    zs:runAction(CCRepeatForever:create(zs_seq))

    local bxjxb_ac = G_getImageSequenceAnimate("ac_lhlj_dock_eff_bxjxb",1,20,0.1)
    local bxjxb_ac1 = G_getImageSequenceAnimate("ac_lhlj_dock_eff_bxjxb",20,20,0.5)
    local bxjxb_seq = G_getActionSequence({bxjxb_ac,bxjxb_ac1,bxjxb_ac,bxjxb_ac1})
    bxjxb:runAction(CCRepeatForever:create(bxjxb_seq))
  
   
    local clickBoxFunc = function ( ... )
        local isAuto = zjdmxVoApi:isAutoLottery()   --如果在自动开箱
        if isAuto then
            zjdmxVoApi:setAutoLotteryStatus(false)
            G_showTipsDialog(getlocal("ac_lhlj_autostoptip"))
            do return end
        end

        if zjdmxVoApi:isHasLastLotteryEquip() then       --展示未处理的装备
            -- self:showChangeEquipNode()
            return
        end

        local num = zjdmxVoApi:getResourceNum("p1")
        if num <= 0 then
            G_showTipsDialog(getlocal("ac_lhlj_boxnull"))
            do return end
        end

        if not self.isClick  then
            do return end
        end
        self.isClick = false
       
        self:doTreasureBoxLottery()
    end
    local dockClickSp = G_addSp(top,ccp(G_getW(top) / 2 + 5,G_getH(top) / 2  - 18),"ac_lhlj_opi1.png",{clickWait = true,callFun = clickBoxFunc,layerNum = self.layerNum,anchorCcp = ccp(0.5,0.5)})
    self.dockClickSp = dockClickSp
    local clickBoxSpFunc = function ( ... )
        self:showChangeEquipNode()
    end
    --未处理的配件icon
    self.treasureBoxSp = G_addSp(top,ccp(G_getW(top) / 2 - 30,G_getH(bottom) / 2 - 4),"ac_lhlj_opi1.png",{clickWait = true,callFun = clickBoxSpFunc,layerNum = self.layerNum,anchorCcp = ccp(0.5,0.5)})
    self.boxTopSp = top
    self.boxBottomSp = bottom
    self:setHideTreasureBoxSp()

    if zjdmxVoApi:isHasLastLotteryEquip() then
        self:setShowTreasureBoxSp()
    end

    local clickBoxLv = function ( ... )
        print("clickBoxLv")
        -- if not self:checkFuncOpen(4) then
        --     do return end
        -- end
        zjdmxVoApi:showBoxUpSD(self.layerNum, nil, function()end)
    end

    --宝箱等级和自动开箱
    local boxLv_sp = G_addSp(self.bgLayer,ccp(207,G_isIphoneX() and 133 or 19),"ac_lhlj_box_level_f.png",{clickWait = true,callFun = clickBoxLv,layerNum = self.layerNum,anchorCcp = ccp(0,0)})
    local auto_lb = G_addLb(boxLv_sp,ccp(G_getW(boxLv_sp) /2,G_getH(boxLv_sp) - 7),vo.boxlv,22,{fColor = ccc3(37,57,64),anchorCcp = ccp(0.5,1)})
    self.box_auto_lb = auto_lb
    self.boxLv_sp = boxLv_sp

    local clickBoxAuto = function ()
        print("clickBoxAuto")
        if not self:checkFuncOpen(4) then
            do return end
        end
        zjdmxVoApi:showBoxAutoSD(self.layerNum)
    end

    local boxAuto_sf = G_addSp(self.bgLayer,ccp(289,G_isIphoneX() and 144 or 30),"ac_lhlj_auto_f.png",{anchorCcp = ccp(0,0)})
    local boxAuto_btn = G_addSp(boxAuto_sf,ccp(8,G_getH(boxAuto_sf) / 2),"ac_lhlj_auto.png",{clickWait = true,callFun = clickBoxAuto,layerNum = self.layerNum,anchorCcp = ccp(1,0.5)})
    local boxNum_lb = G_addLb(boxAuto_sf,ccp(G_getW(boxAuto_sf) /2,G_getH(boxAuto_sf) / 2),vo.boxlv,22,{anchorCcp = ccp(0.5,0.5)})
    self.box_num_lb = boxNum_lb
    self.boxAuto_sf = boxAuto_sf
    self.boxAuto_btn = boxAuto_btn
    self:refreshBoxNumAndAutoLevel()
end 

--刷新宝箱数量和自动开箱等级
function zjdmxMainDialog:refreshBoxNumAndAutoLevel()
    local vo = zjdmxVoApi:getVo()
    self.box_num_lb:setString(zjdmxVoApi:getResourceNum("p1"))
    self.box_auto_lb:setString(vo.boxlv)
end
--抽奖动画
function zjdmxMainDialog:showDrawAni(idx,callback)
    self.sp_color:stopAllActions()
    if not zjdmxVoApi:isHasLastLotteryEquip() then
        do return end
    end

    self:showXlb1()
    local a,ansIdx = zjdmxVoApi:getLotteryPicAndQuaity(self.equipIndex)
    local color_ac = G_getImageSequenceAnimate("ac_lhlj_dock_eff_color" .. idx .. "_",1,9,0.06)
    local color_cb = CCCallFunc:create(function ( ... )
        -- print(idx .. "播放结束")
        if idx == ansIdx then
            self:showXlb2()
            self.ship:setVisible(false)
            self.ship_sbw:setVisible(false)
            self.sp_color:stopAllActions()
            self.sp_color:setVisible(false)
            self:setShowTreasureBoxSp()
            self:checkEndOpenBox()
            if not zjdmxVoApi:isAutoLottery() then
                self:showChangeEquipNode()
            else
                self.isClick = true
            end
            do return end
        end
        idx = idx + 1
        if idx > 8 then
            idx = 1
        end
        self:showDrawAni(idx)
    end)
    local seq = G_getActionSequence({color_ac,color_cb})
    self.sp_color:setVisible(true)
    self.sp_color:runAction(seq)
end 

function zjdmxMainDialog:setShowTreasureBoxSp()
    if not zjdmxVoApi:isHasLastLotteryEquip() then  
        return 
    end
    local epic,quaity = zjdmxVoApi:getLotteryPicAndQuaity(self.equipIndex)
    self.treasureBoxSp:setVisible(true)
    self.treasureBoxSp:setScale(1)
    G_changeSprite(self.treasureBoxSp,epic)  --GL_SRC_ALPHA,GL_ONE
    
    -- G_changeSprite(self.treasureBoxSp,"ac_lhlj_ship_a10001.png")
    G_addOneEff(self.treasureNode,getCenterPoint(self.treasureNode), 10, "ac_lhlj_draw_eff_color" ..quaity .."_", {scale = 0.8,blendInfo = {GL_SRC_ALPHA, GL_ONE},delay = 0.1,  isblend = true, scale = 1.5})
end

function zjdmxMainDialog:setHideTreasureBoxSp()
    -- if not zjdmxVoApi:isHasLastLotteryEquip() then
        self.treasureBoxSp:setVisible(false)
        self.treasureBoxSp:setScale(0)
        if self.treasureNode then
            self.treasureNode:removeAllChildrenWithCleanup(true)
        end
    -- end
end

function zjdmxMainDialog:playTreasureBoxLotteryRewardsAnim(rewards)
    if self.bgLayer==nil then
        return
    end
    math.randomseed(string.sub(string.reverse(tostring(os.time())), 1, 7))
    -- rewards = {lhlj={{p2 = 6,index = 1},{p7 = 6,index = 2}}}
    local rewardList = FormatItem(rewards)
    for k, v in pairs(rewardList) do
        self:randomRewardJump(v.num, v.type, v.key)
    end
end

--金币动画
function zjdmxMainDialog:randomRewardJump(rnum, rtype, rkey)
    local inum, imax = 1, 5
    local narr = {} --拆分奖励数量
    if rnum >= imax then
        inum = imax
        local n = math.floor(rnum / inum)
        local m = math.floor(rnum % inum)
        for i = 1, inum do
            narr[i] = n
            if i <= m then
                narr[i] = narr[i] + 1
            end
        end
    else
        inum = rnum
        for i = 1, inum do
            narr[i] = 1
        end
    end

    --随机弹跳位置
    -- local mid = 25
    -- local rposList = {0, mid * 0.5, mid * 1, mid * 1.5, mid * 2, mid * 2.5, -mid * 0.5, -mid * 1, -mid * 1.5, -mid * 2, -mid * 2.5}
    local rposList = {0, 8, 15, 25, 40, 50, 65, 35, 40, 45, 50, 55, 60, -8, -15, -25, -40, -50, -65, -35, -40, -45, -50, -55, -60}
    local ridx, pv, jnum = 0, 0, 0
    local playProAni = false
    for k, v in pairs(narr) do
        ridx = math.ceil(math.random() * #rposList)
        ridx = math.max(ridx, 1)
        pv = table.remove(rposList, ridx)

        if rtype == "zjdmx" and rkey == "p7" then      --经验
            self:doEXPAnim(v, rtype, rkey, pv, rnum)
            playProAni = true
        elseif rtype == "zjdmx" and rkey == "p2" then  --金币 
            self:doCoinAnim(v, rtype, rkey, pv, rnum)
        else
            self:doRewardRandomJumpAnim(v, rtype, rkey, pv)
        end
    end
    local arr = CCArray:create()
    arr:addObject(CCDelayTime:create(0.7))
    if playProAni == true then
        -- arr:addObject(CCCallFunc:create(function (...)
        --     local proAni = G_addOneEff(self.bgLayer, ccp(G_SW/2-18, G_SH-51), 7, "crazytank_EXPProGlow_", {startIdx = 0, delay = 0.1, isOne = true, isblend = true, blendInfo = {GL_SRC_ALPHA, GL_ONE}, childNum = 15, scale = 1})
        -- end))
    end
    arr:addObject(CCDelayTime:create(0.1))
    arr:addObject(CCCallFunc:create(function (...)
        if rtype == "zjdmx" and (rkey == "p2" or rkey == "p7") then
            self:playNumAni(rkey, rnum)
        end
    end))
    self.bgLayer:runAction(CCSequence:create(arr))
end


function zjdmxMainDialog:playNumAni(rkey, rnum)
    local numPos
    if rkey == "p7" then
        numPos = ccp(220,G_SH - 80)
    else
        numPos = ccp(G_SW  - 100,G_SH - 30)
    end
    local powerLb = G_addBMLb(self.bgLayer, numPos, "+"..rnum, G_CrazytankPowerFontSrc, 22, {anchorCcp = ccp(0, 0.5), scale = 0.5*0.3, zorder = 9})
    powerLb:setOpacity(0)
    local arr = CCArray:create()
    if rkey == "r1" then
        arr:addObject(CCDelayTime:create(0.1))
    end
    arr:addObject(CCSpawn:createWithTwoActions(CCSpawn:createWithTwoActions(CCScaleTo:create(7/30, 0.5),CCFadeTo:create(7/30, 250)),CCMoveBy:create(7/30, ccp(0,20))))
    arr:addObject(CCMoveBy:create(14/30, ccp(0,-20)))
    arr:addObject(CCDelayTime:create(10/30))
    arr:addObject(CCCallFunc:create(function (...)
        powerLb:stopAllActions()
        powerLb:removeFromParentAndCleanup(true)
        powerLb = nil
    end))
    powerLb:runAction(CCSequence:create(arr))
    
end

function zjdmxMainDialog:doCoinAnim(rnum, rtype, rkey, rposx)
    if self.bgLayer==nil then
        return
    end
    rposx = (rkey == "p7") and (rposx + math.random(5, 25)) or rposx
    local ry = {5, 10, 15, 20, 25, 30, 35, 40}
    local rposy = (rkey == "p7") and (25 + ry[math.random(1, #ry)]) or (15 + ry[math.random(1, #ry)])
    local startPosX, startPosY = G_SW * 0.5, G_getPy(self.treasureBoxSp)
    local rx1 = 25 + math.random(10, 25)
    local rx2 = math.random(5, 25)
    local destPos1 = ccp(startPosX + rposx, startPosY + rposy)
    local destPos2 = ccp(destPos1.x + ((rposx < 0) and - rx1 or rx1), destPos1.y)
    local destPos3 = ccp(destPos2.x + ((rposx < 0) and - rx2 or rx2), destPos2.y)
    local jumpHeight = math.random() * 120 + 100
    local endPos = ccp(G_SW - 135,G_SH - 30)

    local rpic = "zjdmx_item_p2.png"
    local ricon = G_addSp(self.bgLayer, destPos3, rpic, {anchorCcp = Anchor.MiddleCenter, scale = 0.5, zorder = 10, opacity = 255})
    -- local riconDot = G_addSp(ricon, ccp(G_getW(ricon)/2,G_getH(ricon)/2), "crazytank_EXPDot.png", {anchorCcp = Anchor.MiddleCenter, scale = 1, zorder = 6, opacity = 255,childNum = -1})
    local riconLine = G_addSp(ricon, ccp(G_getW(ricon)/2,G_getH(ricon)/2), "crazytank_EXPLine.png", {anchorCcp = ccp(0.5,0.9), scale = 1, zorder = 6, opacity = 0,childNum = -1})
    local blendFunc=ccBlendFunc:new()
    blendFunc.src=GL_SRC_ALPHA
    blendFunc.dst=GL_ONE
    riconLine:setBlendFunc(blendFunc)
    -- riconDot:setBlendFunc(blendFunc)

    local lineRotate = -math.deg(math.asin((destPos3.x-endPos.x)/math.sqrt((destPos3.x-endPos.x)*(destPos3.x-endPos.x)+(destPos3.y-endPos.y)*(destPos3.y-endPos.y))))
    riconLine:setRotation(lineRotate)
    riconLine:setScaleY(0)
    local arr = CCArray:create()
    local ccDelay = CCDelayTime:create(math.random() * 0.4 + 0.1)
    arr:addObject(ccDelay)
    arr:addObject(CCCallFunc:create(function (...)
        riconLine:setOpacity(150)
    end))
    arr:addObject(CCEaseSineInOut:create(CCMoveTo:create(15/30, endPos)))

    arr:addObject(CCFadeOut:create(0.1))
    arr:addObject(CCCallFunc:create(function (...)
        local px, py = G_getPx(ricon), G_getPy(ricon)
        ricon:stopAllActions()
        ricon:removeFromParentAndCleanup(true)
        ricon = nil
    end))
    ricon:runAction(CCSequence:create(arr))

    local arr1 = CCArray:create()
    arr1:addObject(ccDelay)
    arr1:addObject(CCScaleTo:create(5/30, 1, 0.75))
    arr1:addObject(CCDelayTime:create(5/30))
    arr1:addObject(CCScaleTo:create(5/30, 1, 0))
    riconLine:runAction(CCSequence:create(arr1))
end

function zjdmxMainDialog:doEXPAnim(rnum, rtype, rkey, rposx)
    rposx = (rkey == "p7") and (rposx + math.random(5, 25)) or rposx
    local ry = {5, 10, 15, 20, 25, 30, 35, 40}
    local rposy = (rkey == "p7") and (25 + ry[math.random(1, #ry)]) or (15 + ry[math.random(1, #ry)])
    local startPosX, startPosY = G_SW * 0.5, G_getPy(self.treasureBoxSp) + 30
    local rx1 = 25 + math.random(10, 25)
    local rx2 = math.random(5, 25)
    local destPos1 = ccp(startPosX + rposx, startPosY + rposy)
    local destPos2 = ccp(destPos1.x + ((rposx < 0) and - rx1 or rx1), destPos1.y)
    local destPos3 = ccp(destPos2.x + ((rposx < 0) and - rx2 or rx2), destPos2.y)
    local jumpHeight = math.random() * 120 + 100
    local endPos = ccp(225,G_SH - 67)

    local rpic = string.format("ac_lhlj_item_%s.png", rkey)
    local ricon = G_addSp(self.bgLayer, destPos3, rpic, {anchorCcp = Anchor.MiddleCenter, scale = (rkey == "p7") and 0.5 or 0.5, zorder = 10, opacity = 255})
    local riconLine = G_addSp(ricon, ccp(G_getW(ricon)/2,G_getH(ricon)/2), "crazytank_EXPLine.png", {anchorCcp = ccp(0.5,0.9), scale = 1, zorder = 6, opacity = 0,childNum = -1})
    local arr = CCArray:create()
    local blendFunc=ccBlendFunc:new()
    blendFunc.src=GL_SRC_ALPHA
    blendFunc.dst=GL_ONE
    riconLine:setBlendFunc(blendFunc)

    local lineRotate = -math.deg(math.asin((destPos3.x-endPos.x)/math.sqrt((destPos3.x-endPos.x)*(destPos3.x-endPos.x)+(destPos3.y-endPos.y)*(destPos3.y-endPos.y))))
    riconLine:setRotation(lineRotate)
    riconLine:setScaleY(0)
    riconLine:setVisible(false)
    local arr = CCArray:create()
    local ccDelay = CCDelayTime:create(math.random() * 0.4)
    arr:addObject(ccDelay)
    arr:addObject(CCCallFunc:create(function (...)
        riconLine:setOpacity(150)
    end))
    arr:addObject(CCEaseSineInOut:create(CCMoveTo:create(15/30, endPos)))

    arr:addObject(CCFadeOut:create(0.1))
    arr:addObject(CCCallFunc:create(function (...)
        local px, py = G_getPx(ricon), G_getPy(ricon)
        ricon:stopAllActions()
        ricon:removeFromParentAndCleanup(true)
        ricon = nil
    end))
    ricon:runAction(CCSequence:create(arr))

    local arr1 = CCArray:create()
    arr1:addObject(ccDelay)
    arr1:addObject(CCScaleTo:create(5/30, 1, 0.75))
    arr1:addObject(CCDelayTime:create(5/30))
    arr1:addObject(CCScaleTo:create(5/30, 1, 0))
    riconLine:runAction(CCSequence:create(arr1))
end

function zjdmxMainDialog:doRewardRandomJumpAnim(rnum, rtype, rkey, rposx)
    rposx = (rkey == "p7") and (rposx + math.random(5, 25)) or rposx
    local ry = {5, 10, 15, 20, 25, 30, 35, 40}
    local rposy = (rkey == "p7") and (25 + ry[math.random(1, #ry)]) or (15 + ry[math.random(1, #ry)])
    local startPosX, startPosY = G_SW * 0.5, G_getPy(self.treasureBoxSp) + 73
    local rx1 = 25 + math.random(10, 25)
    local rx2 = math.random(5, 25)
    local destPos1 = ccp(startPosX + rposx, startPosY + rposy)
    local destPos2 = ccp(destPos1.x + ((rposx < 0) and - rx1 or rx1), destPos1.y)
    local destPos3 = ccp(destPos2.x + ((rposx < 0) and - rx2 or rx2), destPos2.y)
    local jumpHeight = math.random() * 120 + 100

    local rpic = string.format("zjdmx_item_%s.png", rkey)
    local ricon = G_addSp(self.bgLayer, ccp(startPosX, startPosY), rpic, {anchorCcp = Anchor.MiddleCenter, scale = 0.5, zorder = 6, opacity = 0})
    local arr = CCArray:create()

    local bezier1 = ccBezierConfig()
    bezier1.controlPoint_1 = ccp(startPosX + (destPos1.x - startPosX) * 0.5, startPosY + jumpHeight)
    bezier1.controlPoint_2 = bezier1.controlPoint_1
    bezier1.endPosition = destPos1

    local bezier2 = ccBezierConfig()
    bezier2.controlPoint_1 = ccp(destPos1.x + (destPos2.x - destPos1.x) * 0.5, destPos1.y + jumpHeight * 0.35)
    bezier2.controlPoint_2 = bezier2.controlPoint_1
    bezier2.endPosition = destPos2

    local bezier3 = ccBezierConfig()
    bezier3.controlPoint_1 = ccp(destPos2.x + (destPos3.x - destPos2.x) * 0.5, destPos2.y + jumpHeight * 0.15)
    bezier3.controlPoint_2 = bezier3.controlPoint_1
    bezier3.endPosition = destPos3

    arr:addObject(CCDelayTime:create(math.random() * 0.4))
    arr:addObject(CCCallFunc:create(function (...)
        ricon:setOpacity(255)
    end))
    arr:addObject(CCEaseSineInOut:create(CCBezierTo:create(0.4, bezier1)))
    arr:addObject(CCEaseSineInOut:create(CCBezierTo:create(0.3, bezier2)))
    if math.random(1, 2) == 2 then
        arr:addObject(CCEaseSineInOut:create(CCBezierTo:create(0.2, bezier3)))
    end
    -- arr:addObject(CCCallFunc:create(function(...) --PlayEffect(audioCrazypetCfg.expArrived) end))
    local fdar = {0.15, 0.2, 0.25, 0.3}

    arr:addObject(CCFadeOut:create(fdar[math.random(1, #fdar)]))
    arr:addObject(CCCallFunc:create(function (...)
        local px, py = G_getPx(ricon), G_getPy(ricon)
        ricon:stopAllActions()
        ricon:removeFromParentAndCleanup(true)
        ricon = nil

        -- local numLb = G_addBMLb(self.bgLayer, ccp(px, py), string.format("+%d", rnum), G_GoldFontSrc, 25, {anchorCcp = ccp(0.5, 0.5), scale = 0.5, zorder = 6})
        -- local arr = CCArray:create()
        -- arr:addObject(CCMoveBy:create(0.35, ccp(0, 60)))
        -- arr:addObject(CCFadeOut:create(0.15))
        -- arr:addObject(CCCallFunc:create(function (...)
        --     numLb:removeFromParentAndCleanup(true)
        --     numLb = nil
        -- end))
        -- numLb:runAction(CCSequence:create(arr))
    end))

    ricon:runAction(CCSequence:create(arr))
end

function zjdmxMainDialog:checkCanAutoLottery()
    local vo = zjdmxVoApi:getVo()
    local bn = self.auto.bn or 1

    if zjdmxVoApi:getResourceNum("p1") < bn then
        G_showTipsDialog(getlocal("ac_lhlj_boxnull"))
        return false
    end

    if vo.lastlottery and next(vo.lastlottery) then
        G_showTipsDialog(getlocal("ac_lhlj_notautotip"))
        return false
    end

    if self.auto.tz == 1 then
        local p1num, p1max = zjdmxVoApi:getResourceNum("p4"), zjdmxVoApi:getpkpropMax()
        if p1num >= p1max then --委托挑战券数量已达上限
            G_showTipsDialog(getlocal("crazytank_pkpropfull"))
            return false
        end
    end

    return true
end

function zjdmxMainDialog:doTreasureBoxLottery()
    if self:isClosed() then
        do return end
    end
    local vo = zjdmxVoApi:getVo()
    if base.serverTime>vo.acEt-3600*24 and base.serverTime<vo.acEt then
        smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("activity_over"),30)
        do return end
    end
    local num, eq, ew = 1, nil, 1
    local auto = nil
    if zjdmxVoApi:isAutoLottery() then
        if not self.auto then
            self.auto = zjdmxVoApi:getTreasureBoxAutoLotterySettings()
        end
        auto = self.auto
        num = auto.bn --一次性开启宝箱的数量
        eq = auto.eq --委托装备品质
        ew = auto.ew --被替换装备处理方式
    end
    local vo = zjdmxVoApi:getVo()
    
    if zjdmxVoApi:getResourceNum("p1") < num then
        G_showTipsDialog(getlocal("ac_lhlj_boxnull"))

        zjdmxVoApi:setAutoLotteryStatus(false)

        -- self:removeChilunAutoAnim()
        self.isClick = true
        do return end
    end

    self.openBoxTime = G_getCurDeviceMillTime()
    zjdmxVoApi:sockRequest("box.lottery", {num = num, eq = eq}, function (data)
        print("hhhhhhhhaaa.....", self:isClosed())
        if self:isClosed() then
            do return end
        end
        self:refreshBoxNumAndAutoLevel()    --刷新宝箱数量

        if data.reward and next(data.reward) then
            local rewardList = FormatItem(data.reward)
            G_showRewardTip(rewardList)
        end

        self:playTreasureBoxOpenAnim()
    end,nil,function() self.isClick = true end)
end

function zjdmxMainDialog:playTreasureBoxOpenAnim()
    self:initTreasureBoxOpenAnim()
    self.ship:setVisible(true)
    self.ship_sbw:setVisible(true)
    G_DelayTime(self.bgLayer,function ( ... )
        self:showDrawAni(1)
    end,0.5)
end

function zjdmxMainDialog:checkEndOpenBox()
    if self:isClosed() then
        do return end
    end

    if zjdmxVoApi:isAutoLottery() then
        local callback = function (data)
            -- self:setHideTreasureBoxSp()
            G_showTipsDialog(getlocal("ac_lhlj_ship_add_tips"))
            self.isClick = true
            self.equipIndex = 1 
            self:playTreasureBoxLotteryRewardsAnim(data.reward)
            self:refreshTopView()
            if zjdmxVoApi:isAutoLottery() then
                self:doTreasureBoxLottery()
            end
        end
        local able,state = zjdmxVoApi:isAutoFinished()
        if able then
            if state and state == 999 then  --挑战券满了停止的自动开箱
                G_showTipsDialog(getlocal("crazytank_pkpropfull"))
                zjdmxVoApi:setAutoLotteryStatus(false)
            else
                self:showChangeEquipNode()
            end
            -- if zjdmxVoApi:getShowedDialogCount() <= 0 and (not self:isClosed()) then
            --     self:showLotteryEquipCompareDetailView(self.layerNum + 1)
            -- else
                
            -- end
           
            -- G_showTipsDialog(getlocal("ac_lhlj_autostoptip"))
        else
            if not self:isClosed() then
                zjdmxVoApi:sockRequest("equip.sale", {}, function (data)
                    if not self:isClosed() then
                        if data.reward then
                            self:playTreasureBoxLotteryRewardsAnim(data.reward)
                        end
                        self:refreshTopView()
                        G_DelayTime(self.bgLayer,function ( ... )
                            if not self:isClosed() then
                                self:setHideTreasureBoxSp()
                                if zjdmxVoApi:isAutoLottery() then
                                    self:doTreasureBoxLottery()
                                end
                            end
                        end,0.35)
                    end
                end)
            end
        end
    end
end

function zjdmxMainDialog:showXlb1()
    local xlb_ac2 = G_getImageSequenceAnimate("ac_lhlj_dock_eff_xlb",6,9,0.1)
    local xlb_seq = G_getActionSequence({xlb_ac2})
    self.xlb:runAction(xlb_seq)

    local xlbg_ac3 = G_getImageSequenceAnimate("ac_lhlj_dock_eff_xlbg",1,4,0.1)
    local xlbg_seq = G_getActionSequence({xlbg_ac3})
    self.xlbg:runAction(xlbg_seq)
end

function zjdmxMainDialog:showXlb2()
    local xlb_ac3 = G_getImageSequenceAnimate("ac_lhlj_dock_eff_xlb",10,10,0.1)
    local xlb_ac4 = G_getImageSequenceAnimate("ac_lhlj_dock_eff_xlb",1,1,0.1)
    local xlb_seq1 = G_getActionSequence({xlb_ac3,xlb_ac4})
    self.xlb:runAction(xlb_seq1)

    local xlbg_ac1 = G_getImageSequenceAnimate("ac_lhlj_dock_eff_xlbg",10,10,0.1)
    local xlbg_seq1 = G_getActionSequence({xlbg_ac1})
    self.xlbg:runAction(xlbg_seq1)
end

function zjdmxMainDialog:initTreasureBoxOpenAnim()

    local xlb_ac1 = G_getImageSequenceAnimate("ac_lhlj_dock_eff_xlb",1,5,0.1)
    local xlb_ac2 = G_getImageSequenceAnimate("ac_lhlj_dock_eff_xlb",6,9,0.1)
    local xlb_ac3 = G_getImageSequenceAnimate("ac_lhlj_dock_eff_xlb",10,10,0.1)
    local xlb_ac4 = G_getImageSequenceAnimate("ac_lhlj_dock_eff_xlb",1,1,0.1)

    local xlbg_ac1 = G_getImageSequenceAnimate("ac_lhlj_dock_eff_xlbg",10,10,0.5)
    local xlbg_ac2 = G_getImageSequenceAnimate("ac_lhlj_dock_eff_xlbg",1,10,0.1)
    local xlbg_ac3 = G_getImageSequenceAnimate("ac_lhlj_dock_eff_xlbg",1,4,0.1)


    local temp = {xlb_ac1}
    local temp2 = {xlbg_ac1}
    -- for i=1,ansIdx do
    --     table.insert(temp,xlb_ac2)
    --     if i > 1 then
    --         table.insert(temp2,xlbg_ac3)
    --     end
    -- end
    -- table.insert(temp,xlb_ac3)
    -- table.insert(temp,xlb_ac4)

    
    -- table.insert(temp2,xlbg_ac2)

    self.xlb:stopAllActions()
    
    --后续更改-------
    local xlb_seq = G_getActionSequence(temp)
    self.xlb:runAction(xlb_seq)

    self.xlbg:stopAllActions()
    local xlbg_seq = G_getActionSequence(temp2)
    self.xlbg:runAction(xlbg_seq)
end


--任务节点
function zjdmxMainDialog:initTaskNode()
    if self.taskNode and  G_isNull(self.taskNode) == false then
        self.taskRdIcon = nil
        self.taskNode:removeFromParentAndCleanup(true)
        self.taskNode = nil
    end

    if zjdmxVoApi:isMainTaskFinished() then
        do return end
    end

    local mw,mh = 249,61
    local taskNode = CCNode:create()
    taskNode:setAnchorPoint(ccp(0,0))
    taskNode:setPosition(ccp(0,308))
    taskNode:setContentSize(CCSizeMake(mw, mh))
    self.taskNode = taskNode
    self.bgLayer:addChild(taskNode,10)

    self.taskNode:setPositionY(self.top:getPositionY() - G_getH(self.top) - mh)
    -- local  arr = {351,352,359,366,369}
    local clickTask = function ( ... )
        local haveReward, curTaskCfg = zjdmxVoApi:haveTaskReward()
        if not haveReward then

        else
            zjdmxVoApi:sockRequest("task.reward", {}, function (data)
                local vo = zjdmxVoApi:getVo()
                local taskId, finishedNum = vo.task[1] or 1, vo.task[2] or 0
                if self:isClosed() then
                    do return end
                end
    
                if data.reward then
                    self:moveTaskRewardBezier(data.reward)
                end
                self:checkUnlock()
                self.zjdmxMainUiBtnCtrl:refreshBtnList()
            end)
        end
    end

    local tbg = G_addSp(taskNode, ccp(0,0), "ac_lhlj_task_f.png", {clickWait = true,layerNum = self.layerNum,callFun = clickTask,anchorCcp=ccp(0,0)})
    self.task_bg = tbg
    local rdIcon = G_addSp(taskNode, ccp(0,mh / 2), "zjdmx_item_p1.png", {scale = 0.8,anchorCcp=ccp(0,0.5)})
    self.rdNumLb = G_addLb(rdIcon, ccp(G_getW(rdIcon)-5, 5),'',25,{anchorCcp = ccp(1,0)})
    local taskName = G_addWrapLb(taskNode, ccp(80,mh / 2),"",G_getLS(18,16), 257, {childNum = 1,anchorCcp=ccp(0,0.5), lbType="left"})
   
    self.taskName = taskName
    self.taskRdIcon = rdIcon

    self:refreshTaskNode()
end 

function zjdmxMainDialog:checkUnlock()
    local flag,pass = zjdmxVoApi:isUnlockFight()
    if flag then
        self:showCoreSkillUnLockAni()
    end
    if pass==true then
        self.zjdmxMainUiBtnCtrl:showChapterBtn()
    end
end

function zjdmxMainDialog:showCoreSkillUnLockAni()
    self.zjdmxMainUiBtnCtrl:hideChapterBtn()
    if self.unLockEffectLayer then
        self.unLockEffectLayer:removeAllChildrenWithCleanup(true)
        self.unLockEffectLayer = nil
    end
    G_ap("public/poseidon/poseidonEffect1")
    G_ap("public/poseidon/poseidonEffect2")
    self.unLockEffectLayer = CCLayer:create()
    self.bgLayer:addChild(self.unLockEffectLayer,10)
    
    local blackMask = G_addBlackLayer(self.unLockEffectLayer, 0)
    local ofsetY = G_SH - 568
    local jjgl = G_addOneEff(self.unLockEffectLayer,ccp(G_SW / 2,ofsetY),20,"pdn_unlock_skill_jjg_",{isOne = true,anchorCcp=ccp(0.5,0.5),blendInfo={GL_SRC_ALPHA,GL_ONE}})
    
    G_DelayTime(self.unLockEffectLayer,function()
        local uibk = G_addSp(self.unLockEffectLayer,ccp(G_SW / 2,ofsetY),"pdn_skill_fl.png",{
            anchorCcp=ccp(0.5,0.5),
            scale = 0.25,  -- 初始缩放比例
            -- childNum = 30,
        })
        local sicon = G_addSp(uibk,getCenterPoint(uibk),"ac_lhlj_btn_xh.png",{scale = 3,anchorCcp=ccp(0.5,0.5)})
        
        uibk:runAction(G_getActionSequence({
            -- 缩放动画
            G_getActionSpawn({
                CCScaleTo:create(0.1, 0.65),
                -- CCEaseInOut:create(CCScaleTo:create(0.1, 0.65), 2), -- 0-0.1s
                CCFadeTo:create(0.1, 255)  -- 保持完全可见
            }),
            CCScaleTo:create(0.3, 0.8),
            -- CCEaseInOut:create(CCScaleTo:create(0.3, 0.8), 2),  -- 0.1-0.4s
            CCScaleTo:create(0.2,0.4),
            -- CCEaseInOut:create(CCScaleTo:create(0.2,0.4), 2),  -- 0.4-0.6s
            CCDelayTime:create(0.7),
            -- CCEaseInOut:create(CCMoveTo:create(0.7,ccp(85,G_SH - 715)),3),  -- 0.1-0.4s
            CCMoveTo:create(0.7,ccp(580,80)),
            CCCallFunc:create(function()  -- 必须移除节点
                uibk:removeFromParentAndCleanup(true)
                if self.unLockEffectLayer then
                    G_rp("public/poseidon/poseidonEffect1")
                    G_rp("public/poseidon/poseidonEffect2")
                    self.unLockEffectLayer:removeAllChildrenWithCleanup(true)
                    self.unLockEffectLayer = nil
                    if self.coreSkillMask then
                        self.coreSkillMask:removeAllChildrenWithCleanup(true)
                        self.coreSkillMask = nil
                    end
                    self.zjdmxMainUiBtnCtrl:showChapterBtn()
                end
            end)
        }))
        local bfgl = G_addOneEff(self.unLockEffectLayer,ccp(G_SW / 2,ofsetY),10,"pdn_unlock_skill_bfg_",{isOne = true,anchorCcp=ccp(0.5,0.5),blendInfo={GL_SRC_ALPHA,GL_ONE}})
    end,2)

    G_DelayTime(self.unLockEffectLayer,function()
        local effBack = function()
           
        end
        local bklz = G_addOneEff(self.unLockEffectLayer,ccp(G_SW / 2,ofsetY),6,"pdn_unlock_skill_bkg_",{callBack = effBack,isOne = true,anchorCcp=ccp(0.5,0.5),blendInfo={GL_SRC_ALPHA,GL_ONE}})
    end,2.5)

    local lock = G_addSp(self.unLockEffectLayer,ccp(G_SW / 2,ofsetY),"pdn_skill_lock.png",{opacity = 0,childNum = 99,anchorCcp=ccp(0.5,0.5)})
    local unlockAinCfg = {
        G_getActionSpawn({  -- 同时执行缩放和旋转
            -- 缩放动画序列
            G_getActionSequence({
                CCEaseInOut:create(CCScaleTo:create(0.3, 0.4), 3),
                CCEaseInOut:create(CCScaleTo:create(0.4, 0.5), 3),
                CCEaseInOut:create(CCScaleTo:create(0.2, 0.4), 3),
                CCEaseInOut:create(CCScaleTo:create(0.2, 0.25), 3),
                CCEaseInOut:create(CCScaleTo:create(0.2, 0.3), 3),
                CCEaseInOut:create(CCScaleTo:create(0.2, 0.15), 3),
                CCEaseInOut:create(CCScaleTo:create(0.1, 0.25), 3),
                CCEaseInOut:create(CCScaleTo:create(0.1, 0.15), 3),
                CCEaseInOut:create(CCScaleTo:create(0.1, 0.25), 3),
                CCEaseInOut:create(CCScaleTo:create(0.1, 0.15), 3),
                CCEaseInOut:create(CCScaleTo:create(0.1, 0), 3),
            }),
            
            -- 旋转动画序列
            G_getActionSequence({
                CCRotateTo:create(0.3, 0),       -- 0-0.3s保持0度
                CCRotateTo:create(0.4, 15),      -- 0.3-0.7s旋转到15度
                CCRotateTo:create(0.2, -15),     -- 0.7-0.9s旋转到-15度
                CCRotateTo:create(0.1, 10),      -- 0.9-1.0s旋转到10度
                CCRotateTo:create(0.1, -10),     -- 1.0-1.1s旋转到-10度
                CCRotateTo:create(0.1, 10),      -- 1.1-1.2s旋转到10度
                CCRotateTo:create(0.1, 10),      -- 1.2-1.3s保持10度
                CCRotateTo:create(0.2, -10),     -- 1.3-1.5s旋转到-10度
                CCRotateTo:create(0.1, 10),      -- 1.5-1.6s旋转到10度
                CCRotateTo:create(0.1, -10),     -- 1.6-1.7s旋转到-10度
                CCRotateTo:create(0.1, 10),      -- 1.7-1.8s旋转到10度
                CCRotateTo:create(0.1, -10),     -- 1.8-1.9s旋转到-10度
                CCRotateTo:create(0.1, 0)       -- 1.9-2.0s回到0度
            }),
            G_getActionSequence({
                CCEaseInOut:create(CCFadeTo:create(0.3, 255), 2)  -- 带缓动的透明度变化
            })
        })
    }
    lock:runAction(unlockAinCfg[1])  -- 运行动画组合
    --黑色遮罩
    --0-0.1 透明度 从0 - 1
    --0.1-3 透明度 1
    --3-3.5 透明度是 1 - 0
    blackMask:runAction(G_getActionSequence({
        CCFadeTo:create(0.1, 180),        -- 0-0.1秒 透明渐变到完全可见
        CCDelayTime:create(2.9),          -- 0.1-3秒 保持可见
        CCFadeTo:create(0.5, 0),          -- 3-3.5秒 渐变透明消失
        CCCallFunc:create(function()      -- 动画完成后移除
            blackMask:removeFromParentAndCleanup(true)
        end)
    }))
end


function zjdmxMainDialog:refreshTaskNode()
    local vo = zjdmxVoApi:getVo()
    if zjdmxVoApi:isMainTaskFinished() then
        if self.taskNode and  G_isNull(self.taskNode) == false then
            self.taskRdIcon = nil
            self.taskNode:removeFromParentAndCleanup(true)
            self.taskNode = nil
        end
        do return end
    end

    local taskId, finishedNum = vo.task[1] or 1, vo.task[2] or 0

    local taskCfg = zjdmxVoApi:getTaskCfg(taskId)

    local nameLbColor = finishedNum >= taskCfg.p1 and ccc3(14,249,124) or ccc3(255, 255, 255)

    local num = taskCfg.p1
    if taskCfg.type == "cg2" or taskCfg.type == "cg3" then
        num = 1
    end
    local taskStr = zjdmxVoApi:getTaskDescById(taskId).." "..string.format("(%d/%d)", finishedNum, num)
    self.taskName:setString(taskStr)
    self.taskName:setColor(nameLbColor)

    local reward = FormatItem(taskCfg.re)[1]
    G_changeSprite(self.taskRdIcon,reward.pic)
    self.rdNumLb:setString("x"..reward.num)
end


function zjdmxMainDialog:showCloudMove()
    local cloudPosCfg = {ccp(-247, G_SH -371),ccp(12, G_SH -272),ccp(-306,G_SH- 150)}

    for i = 1,#cloudPosCfg do
        local cloudSp = G_addSp(self.shipListLayer,cloudPosCfg[i],"ac_lhlj_cloud" .. i .. ".png",{anchorCcp = ccp(1, 0.5)})
        local move = CCMoveTo:create(40,ccp(G_SW + G_getW(cloudSp),cloudPosCfg[i].y))
        local func = CCCallFunc:create(function() 
            cloudSp:setPosition(cloudPosCfg[i])
        end)
        local seq = G_getActionSequence({move,func})
        cloudSp:runAction(CCRepeatForever:create(seq))
    end
end

function zjdmxMainDialog:moveTaskRewardBezier(rewardTb,callBack)
    local reward = FormatItem(rewardTb)[1]
    local node = nil
    if reward.key == "p1" then
        node = self.boxAuto_sf
    elseif reward.key == "p3" then
        node = self.boxLv_sp
    elseif reward.key == "p4" then
        node = self.zjdmxMainUiBtnCtrl:getBtnByTag(1111)
    elseif reward.key == "p8" then
        node = self.shipEquipArr[8].eq_bg
    elseif reward.key == "p5" then
        node = self.shipEquipArr[7].eq_bg
    else
        G_showRewardTip(FormatItem(rewardTb))
    end
    if not node then do return end end
    if not self.taskRdIcon then
        do return end
    end
    self.taskRdIcon:setVisible(false)
    local x = 100
    local y = 60
    local rdIconPos = self.taskRdIcon:convertToWorldSpaceAR(ccp(0,0));
    local nodePos = self.bgLayer:convertToNodeSpace(rdIconPos);

    local rIcon = G_addSp(self.bgLayer, nodePos, reward.pic, {childNum = 110,scale = 0.8,anchorCcp=ccp(0,0.5)})

    local worldPos = node:convertToWorldSpace(ccp(0,0));
    -- local localPos = self.taskNode:convertToNodeSpace(ccp(worldPos.x - G_getW(rIcon) / 2, worldPos.y - G_getH(rIcon) / 2));
    local localPos = self.bgLayer:convertToNodeSpace(worldPos);
    
    local childNode = {x = G_getPx(rIcon),y = G_getPy(rIcon)}

    local arr = CCArray:create()
    local bezier1 = ccBezierConfig()
    bezier1.controlPoint_1 = ccp(x + childNode.x, childNode.y + y)
    bezier1.controlPoint_2 =ccp(x + localPos.x, localPos.y + y)
    bezier1.endPosition =ccp(localPos.x + G_getW(node,true)/2 - 40,localPos.y + G_getH(node,true)/2)
    
    local dt = math.random() * 0.4
    arr:addObject(CCDelayTime:create(dt))
    arr:addObject(CCEaseSineInOut:create(CCBezierTo:create(0.4, bezier1)))
    local fdar = {0.15, 0.2, 0.25, 0.3}

    arr:addObject(CCFadeOut:create(fdar[math.random(1, #fdar)]))
    arr:addObject(CCCallFunc:create(function (...)
        if self.taskRdIcon then
            self.taskRdIcon:setVisible(true)
        end
        if rIcon then
            rIcon:removeFromParentAndCleanup(true)
        end
        if callBack then
            callBack()
        end
    end))
    rIcon:runAction(CCSequence:create(arr))
end

function zjdmxMainDialog:moveShipBezier(callBack,delay)
    self:setShowTreasureBoxSp()

    local childWorldPos = self.treasureBoxSp:convertToWorldSpace(ccp(0,0));
    local worldPos = self.open_jg:convertToWorldSpace(ccp(0,0));
    local localPos = self.treasureBoxSp:getParent():convertToNodeSpace(worldPos);
    local x = -165

    local childNode = {x = G_getPx(self.treasureBoxSp),y = G_getPy(self.treasureBoxSp)}

    local arr = CCArray:create()
    local bezier1 = ccBezierConfig()
    bezier1.controlPoint_1 = ccp(x + childNode.x, childNode.y)
    bezier1.controlPoint_2 =ccp(x + localPos.x, localPos.y)
    bezier1.endPosition =ccp(localPos.x, localPos.y)
    
    local dt = delay or math.random() * 0.4
    arr:addObject(CCDelayTime:create(dt))
    arr:addObject(CCCallFunc:create(function (...)
        if self.treasureNode then
            self.treasureNode:removeAllChildrenWithCleanup(true)
        end
    end))
    arr:addObject(CCEaseSineInOut:create(CCBezierTo:create(0.4, bezier1)))
    local fdar = {0.15, 0.2, 0.25, 0.3}

    arr:addObject(CCFadeOut:create(fdar[math.random(1, #fdar)]))
    arr:addObject(CCCallFunc:create(function (...)
        self.treasureBoxSp:setPosition(self.treasureNode:getPosition())
        self.treasureBoxSp:setOpacity(255)

        if callBack then
            self.equipIndex = 1
            callBack()
            self.isClick = true
        else
            self.equipIndex = self.equipIndex + 1
            self:setHideTreasureBoxSp()
            local vo = zjdmxVoApi:getVo()
            if self.equipIndex > SizeOfTable(vo.lastlottery) then
                zjdmxVoApi:sockRequest("equip.addShip", {}, function (data)
                    G_showTipsDialog(getlocal("ac_lhlj_ship_add_tips"))
                    self.isClick = true
                    self.equipIndex = 1 
                    self:playTreasureBoxLotteryRewardsAnim(data.reward)
                    self:refreshTopView()
                    if zjdmxVoApi:isAutoLottery() then
                        self:doTreasureBoxLottery()
                    end
                end)
            else
                self:moveShipBezier()
            end
        end
    end))

    self.treasureBoxSp:runAction(CCSequence:create(arr))
end

--原地位移
function zjdmxMainDialog:showShipMove(sp,time)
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

function zjdmxMainDialog:checkFuncOpen(fid)
    local flag, unlockTaskId = zjdmxVoApi:isFuncOpen(fid)
    if not flag then
        if unlockTaskId then
            local task = zjdmxVoApi:getCurTask()
            local id = zjdmxVoApi:getTaskCfg(task[1]).id
            G_showTipsDialog(getlocal("crazytank_funcopen_tip", {unlockTaskId - id + 1}))
        else
            G_showTipsDialog(getlocal("ac_kxz_unlock_tips"))
        end
    end

    return flag
end


function zjdmxMainDialog:isClosed()
    if self.bgLayer == nil or tolua.cast(self.bgLayer, "CCLayer") == nil then
        return true
    end
    return false
end


function zjdmxMainDialog:tick()
    if self.zjdmxMainUiBtnCtrl and self.zjdmxMainUiBtnCtrl.tick then
        self.zjdmxMainUiBtnCtrl:tick()
    end
end
