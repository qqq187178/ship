
acLhljBoxMainDialog=commonDialog:new()
local ipadOffsetY = 160
function acLhljBoxMainDialog:new(layerNum)
    local nc={}
    setmetatable(nc,self)
    self.__index=self
    self.layerNum=layerNum
    self.accessoryArr = {}
    self.shipEquipArr = {}
    self.shipAniArr = {}
    self.isClick = true
    self.equipIndex = 1                        --记录船的数量
    self.mainBtnCtrl = nil
    self.mainTankTime = G_getCurDeviceMillTime()
    self.drawArr = {337,353,355,357,360,362,364}    --指引抽奖的引导步骤
    self.taskArr = {351,352,359,366,369}
    base.pauseSync = true
    G_ap("public/crazytank/guildImages",1)      --引导
    G_ap("public/acLhlj/acLhljBattleEff1")      --水波纹
    G_ap("public/acLhlj/acLhljShipDieEff")      --船死亡动画
    G_ap("public/crazytank/crazytank_imgs2", nil, true) --飞经验的特效
    G_ap("public/acLhlj/acLhljImage1")  
    G_ap("public/acLhlj/acLhljImage2")
    G_ap("public/acLhlj/acLhljDockEff")  
    G_ap("public/acLhlj/acLhljDockEff2")  
    G_ap("public/acLhlj/acLhljBoxEquip")  
    G_ap("public/acLhlj/acLhljBoxShip") 
    G_ap("public/acLhlj/acLhljBoxEff")  
    -- G_ap("public/acLhlj/acLhlj_propIcon")  
    -- G_ap("public/acJjjg/acJjjgImages")  --飘云彩
    self.vo = acLhljBoxVoApi:getVo()
    base:addNeedRefresh(self)
    return nc
end

function acLhljBoxMainDialog:dispose()
    G_rp("public/crazytank/guildImages",1)
    G_rp("public/acLhlj/acLhljBattleEff1")
    G_rp("public/acLhlj/acLhljShipDieEff")      --船死亡动画
    G_rp("public/crazytank/crazytank_imgs2", nil, true) --飞经验的特效
    G_rp("public/acLhlj/acLhljImage1")  
    G_rp("public/acLhlj/acLhljImage2")
    G_rp("public/acLhlj/acLhljDockEff")  
    G_rp("public/acLhlj/acLhljDockEff2")  
    G_rp("public/acLhlj/acLhljBoxEquip") 
    G_rp("public/acLhlj/acLhljBoxShip") 
    G_rp("public/acLhlj/acLhljBoxEff")  
    -- G_rp("public/acJjjg/acJjjgImages")  --飘云彩
    G_rj("public/acLhlj/ac_lhlj_main_bg.jpg")  
    G_rj("public/acLhlj/ac_lhlj_cw_bg.png")
    -- G_rp("public/acLhlj/acLhlj_propIcon")
    base:removeFromNeedRefresh(self)

    if self.dialogListener then
        eventDispatcher:removeEventListener("LhljBox.message",self.dialogListener)
        self.dialogListener = nil
    end

    if self.mainBtnCtrl and self.mainBtnCtrl.dispose then
        self.mainBtnCtrl:dispose()
        self.mainBtnCtrl = nil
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
function acLhljBoxMainDialog:initTableView()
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
   
    acLhljBoxVoApi:getFleetInfo()
    self.vo = acLhljBoxVoApi:getVo()
    self.cfg = acLhljBoxVoApi:getCfg()
    self.playerGrowCfg = acLhljBoxVoApi:getGrowCfg()

    --事件监听
    local function dialogListener(event,data)
        if G_checkCanRrefreshAfterRequest(self) then
            if data.type == "equip.use" or data.type == "equip.sale"then            --装备或者卖出
                self:setHideTreasureBoxSp()
                if data.type == "equip.use" then
                    self:refreshAllAccessory()
                    for k,v in pairs(acLhljBoxCfg.useEquipAfterGuide) do
                        if not crazyTankGuideMgr:checkGuide(v) and crazyTankGuideMgr:checkGuide(k) then
                            if v == 355 then
                                crazyTankGuideMgr:setGuideStepField(v,self.dockClickSp)
                            else
                                crazyTankGuideMgr:setGuideStepField(v,self.task_bg)
                            end
                            crazyTankGuideMgr:showGuide(v)
                            break
                        end
                    end
                end
                if not acLhljBoxVoApi:isHasLastLotteryEquip() then  
                    if acLhljBoxVoApi:isAutoLottery() then
                        self:doTreasureBoxLottery()
                    end
                end
                self:refreshTopView()
            elseif data.type == "equip.addShip" then    --船入港
                 local callback = function()
                    self.isClick = true
                    self:setHideTreasureBoxSp()
                 end
                self.isClick = false
                if data.shipData then
                    local delay = 0.3
                    local tempLastlottery = data.shipData.ship
                    local max = SizeOfTable(tempLastlottery)
                    for k,v in pairs(tempLastlottery) do
                        if k == 1 then
                            local ptb = {node = self.treasureBoxSp,noRemove = true}
                            self:moveShipBezierAll(ptb)
                        else
                            G_DelayTime(self.bgLayer,function ( ... )
                                local epic,quaity = acLhljBoxVoApi:getLotteryPicAndQuaity(k,v)
                                local sp  = G_addSp(self.boxTopSp,ccp(G_getW(self.boxTopSp) / 2 - 30,G_getH(self.boxBottomSp) / 2 - 4),epic,{anchorCcp = ccp(0.5,0.5)})
                                local ptb1 = {node = sp}
                                if k >= max then
                                    ptb1.callback = callback
                                    ptb1.reward = data.shipData.reward
                                end
                                self:moveShipBezierAll(ptb1)
                            end,k * delay - 0.3)
                        end
                    end
                else
                    self:moveShipBezier(callback)
                end
                --
            elseif data.type == "equip.useShip" then    --上阵船
                self:refreshAllEquip()
                self:refreshTopView()       --刷新战力
                --播放切换船的特效
                if data.index then
                    self:playChangeShipEff(data.index)
                end

                for k,v in pairs(acLhljBoxCfg.useShipAfterGuide) do
                    if not crazyTankGuideMgr:checkGuide(v) and crazyTankGuideMgr:checkGuide(k) then
                        crazyTankGuideMgr:setGuideStepField(v,self.task_bg)
                        crazyTankGuideMgr:showGuide(v)
                        break
                    end
                end
            elseif data.type == "autolottery" then      --自动开箱
                self.auto = acLhljBoxVoApi:getTreasureBoxAutoLotterySettings()
                if not self:checkCanAutoLottery() then
                    do return end
                end
                local isAuto = acLhljBoxVoApi:isAutoLottery()   --如果在自动开箱
                if isAuto then
                    G_showTipsDialog(getlocal("crazytank_boxautolottery_tips"))
                    do return end
                end
                acLhljBoxVoApi:setAutoLotteryStatus(true)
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
                self:refreshOneShip(data.index or 1)
            end
        end
    end
    self.dialogListener=dialogListener
    eventDispatcher:addEventListener("LhljBox.message",self.dialogListener)


    G_addSp_noPlist(self.bgLayer, "public/acLhlj/ac_lhlj_main_bg.jpg", ccp(G_SW / 2, G_SH), {anchorCcp=ccp(0.5, 1)})

    --船坞底图
    local cwy =  G_SH - 500
    G_addSp_noPlist(self.bgLayer, "public/acLhlj/ac_lhlj_cw_bg.png", ccp(G_SW / 2,G_isIPad(cwy + ipadOffsetY,cwy)), {anchorCcp=ccp(0.5, 1)})

    --道具列表
    local propNode = acLhljBoxVoApi:showPropListNode(self.layerNum + 1,self) 
    self.bgLayer:addChild(propNode,8)
    propNode:setPosition(ccp(G_SW - G_getW(propNode) - 90,G_SH - 50))
    self.propNode = propNode

    local openJgFunc = function ( ... )
        if not self:checkFuncOpen(18) then  --18是 1号位配置需要解锁的任务序号
            do return end
        end
        local params = {
            pos = 1
        }
        acLhljBoxVoApi:showBoxNavalSD(self.layerNum + 1,self,params)
    end
    local open_jg = G_addSp(self.bgLayer,ccp(50,50),"ac_lhlj_open_jg.png",{clickWait = true,callFun = openJgFunc,layerNum = self.layerNum,anchorCcp=ccp(0.5,0.5)})
    self.open_jg = open_jg
    local returnFunc = function ( ... )
        acLhljBoxVoApi:setAutoLotteryStatus(false)
        base.pauseSync = false
        self.isExit = true
        self:close()
    end
    local exit = G_addSp(self.bgLayer,ccp(0,G_SH -100),"ac_lhlj_return.png",{clickWait = true,callFun = returnFunc,layerNum = self.layerNum,anchorCcp=ccp(0,1)})

    --刷新头像
    self:initHeadNode()

    --海里船的列表
    self:initShipListAni()

    --装备列表
    self:initEquipLayer()

   --初始化任务
    self:initTaskNode()

    --船坞动画
    self:initDockAniNode()

    --活动列表
    self:initActivityBtnList()
    -- self:setGuideNode()
   
    if not crazyTankGuideMgr:checkGuide(330) then
        crazyTankGuideMgr:showGuide(330)
    else
        local taskId, finishedNum = self.vo.task[1] or 1, self.vo.task[2] or 0
        if taskId <= 1 and not crazyTankGuideMgr:checkGuide(336) then
            crazyTankGuideMgr:showGuide(336)
        end
    end

    G_addInfoBtn_lhlj(self.top, self.layerNum, ccp(G_getW(self.top) - 15, G_getH(self.top) + 7), 6, "ac_lhlj_info", {anchorCcp = ccp(1, 0)}) 
end 

function acLhljBoxMainDialog:initActivityBtnList()
    if self.mainBtnCtrl==nil then
        require "luascript/script/global/mainUiBtnCtrl"
        self.mainBtnCtrl = mainUiBtnCtrl
    end
    self.mainBtnCtrl:init(self.bgLayer, self.layerNum)
end

function acLhljBoxMainDialog:initShipListAni()
    if self.shipListLayer and  G_isNull(self.shipListLayer) == false then
        self.shipListLayer:removeFromParentAndCleanup(true)
        self.shipListLayer = nil
    end

    self.shipListLayer = CCLayer:create()
    self.shipListLayer:setAnchorPoint(ccp(0,0))
    self.shipListLayer:setPosition(0, 0)
    self.bgLayer:addChild(self.shipListLayer)

    local shipAniCfg = acLhljBoxCfg.shipAniCfg 
    for k,v in pairs(shipAniCfg) do
        local xsh_ani
        local sbPos = v.isHM and ccp(110,53) or ccp(105,48)
        local node = G_addNode(self.shipListLayer,ccp(v.pos.x + 30,G_SH - v.pos.y + 30),{size = CCSizeMake(154,77), anchorCcp = ccp(0,0)})
        local eff_ani=G_addOneEff(node, sbPos,10, "ac_lhlj_ship_cds_eff_", {scale = v.isHM and 0.8 or 0.5,blendInfo={GL_SRC_ALPHA,GL_ONE},anchorCcp=ccp(0.5,0.5)})
        local ship_icon = G_addSp(node,ccp(G_getW(node) / 2,G_getH(node) /2),"crazyship_equip_a01.png",{scale = v.isHM and 0.8 or 1,childNum = 1,tag = tonumber(k),anchorCcp = ccp(0.5,0.5)})
        if not v.isHM then
            self:showShipMove(ship_icon,k * 0.15)
        else
            xsh_ani=G_addOneEff(node,ccp(119,72),10, "ac_lhlj_ship_xsh_eff_", {scale = 1,blendInfo={GL_SRC_ALPHA,GL_ONE},anchorCcp=ccp(0.5,0.5)})
        end
        self.shipAniArr[k] = {xsh_ani = xsh_ani,node = node,eff = eff_ani, icon = ship_icon}
    end
    self:showCloudMove()
end

--刷新头像
function acLhljBoxMainDialog:initHeadNode()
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
    -- local zlBg = G_addSp(photoSp, ccp(G_getW(photoSp),0), "ac_lhlj_zld.png", {anchorCcp=ccp(0,0)})
    local zl_icon = G_addSp(nameBg, ccp(17, G_getH(nameBg) - 30), "ac_lhlj_zl.png", {anchorCcp=ccp(0,0.5)})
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



function acLhljBoxMainDialog:refreshTopView()
  
    if self.vo.level >= self.playerGrowCfg.maxlv then
        self.exprogressLb:setString(getlocal("donatePointMax"))
        self.exprogressTimer:setPercentage(100)
    else
        local curExp, needExp = self.vo.p7 or 0, self.playerGrowCfg.exp[self.vo.level + 1]
        self.exprogressLb:setString(string.format("%d/%d", curExp, needExp))
        self.exprogressTimer:setPercentage((curExp / needExp) * 100)
    end
  
    self.playerLv:setString(getlocal("fightLevel", {self.vo.level or 1}))
    local pow = acLhljBoxVoApi:getPower() --acLhljBoxVoApi:powerFormat(acLhljBoxVoApi:getPower())
    self.powerLb:setString(pow)

    if self.troopsNumLb and G_isNull(self.troopsNumLb) == false then
        local tNum = acLhljBoxVoApi:getTroopsNum()
        self.troopsNumLb:setString(tNum)
    end
end

function acLhljBoxMainDialog:initEquipLayer()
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

    local top = G_addSp(self.equipLayer,ccp(G_SW / 2,G_isIPad(y1 + ipadOffsetY,y1)),"ac_lhlj_mid_top.png",{anchorCcp = ccp(0.5,1)})
    local bottom = G_addSp(self.equipLayer,ccp(G_SW / 2,G_isIPad(y2 + ipadOffsetY,y2)),"ac_lhlj_mid_bottom.png",{anchorCcp = ccp(0.5,1)})
    self.bottom = bottom
    self.top = top
    -- 带兵量
    local function showHMAtt()
        if G_checkClickEnable() == false then
            do return end
        else
            base.setWaitTime = G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)
        -- 航母属性详情
        local equipHM = acLhljBoxVoApi:getEquipedHMData()
        if not(equipHM) or equipHM[1] == nil then
            G_showTipsDialog(getlocal("ac_lhlj_tips_noHM"))
            do return end
        end
        acLhljBoxVoApi:showHMAttInfoSD(self.layerNum+1)
    end
    local tNumBg = G_addSp(top,ccp(170, G_getH(top) - 81),"ac_lhlj_tNumBg.png",{anchorCcp = ccp(1, 0), layerNum=self.layerNum, touchNum=3, callFun=showHMAtt})
    local tIcon = G_addSp(tNumBg,ccp(G_getW(tNumBg)-127, G_getH(tNumBg)/2),"ac_lhlj_tIcon.png",{anchorCcp = ccp(0.5, 0.5), noTouch=true})
    local troopsNum = acLhljBoxVoApi:getTroopsNum()
    self.troopsNumLb = G_addLb(tNumBg,ccp(tIcon:getPositionX()+G_getW(tIcon)/2+5, tIcon:getPositionY()),troopsNum,22,{fColor=ccc3(163, 216, 235),anchorCcp = ccp(0, 0.5)})
    --打开军港详情编辑阵型
    local editShip = function(t1,t2,tag)
        if tag == 8 then    --航母
            local function equipCallBack()
                self:refreshOneShip(8)
            end
            acLhljBoxVoApi:showHMPanel(self.layerNum+1, equipCallBack)
        elseif tag == 7 then    --飞机
            if(crazyTankGuideMgr.isGuiding and crazyTankGuideMgr.curStep and crazyTankGuideMgr.curStep==343)then
                crazyTankGuideMgr:toNextStep()
            end
            if not self:checkFuncOpen(2) then  
                do return end
            end
            acLhljBoxVoApi:showplanePanel(self.layerNum+1)
        else
            local params = {
                pos = tag
            }
            if not self:checkFuncOpen(tag + 17) then  -- +17 是因为配置里是从18开始的 没有别的意义
                do return end
            end
            if(crazyTankGuideMgr.isGuiding and crazyTankGuideMgr.curStep and crazyTankGuideMgr.curStep==349)then
                crazyTankGuideMgr:toNextStep()
            end
            acLhljBoxVoApi:showBoxNavalSD(self.layerNum + 1,self,params)
            self:setShipSelSp(tag,true)
        end
    end

    --装备列表
    local equipCfg = acLhljBoxCfg.equipCfg 
    for k,v in pairs(equipCfg) do
        local size = v.isHM and CCSizeMake(311, 77) or CCSizeMake(154, 77)
        local y = G_SH - v.pos.y 
        local node = G_addNode(self.equipLayer,ccp(v.pos.x,G_isIPad(y + ipadOffsetY,y)),{zorder= 1,size = size, anchorCcp = ccp(0.5,0.5)})
        local eq_bg = G_addSp(node,getCenterPoint(node),v.unLockImg,{clickWait = true,tag = tonumber(k),layerNum = self.layerNum,callFun = editShip,anchorCcp = ccp(0.5,0.5)})
        local px = v.isFlipX and 3 or 19
        local pk = k > 6 and 1 or k 
        G_addSp(node,ccp(px, G_getH(node)),"ac_lhlj_ship_num" .. pk .. ".png",{clickWait = true,scaleX = k > 6 and 0 or 1,tag = tonumber(k),layerNum = self.layerNum,callFun = nil,anchorCcp = ccp(0,1)})
        local ship_icon = G_addSp(node,ccp(G_getW(node) / 2,G_getH(node) /2),"crazyship_equip_a01.png",{tag = tonumber(k),anchorCcp = ccp(0.5,0.5)})
        ship_icon:setScale(v.isHM and 0.7 or 1)
        local lx = v.isHM and 18 or (v.isFlipX and 23 or 8)
        -- local level_lb = G_addLb(node,ccp(G_getW(node) - lx,-2),"150",G_getLS(18,18),{bold = true,anchorCcp = ccp(1,0)})
       
        local level_lb = G_addBMLb(node,ccp(G_getW(node) - lx,1),88, G_LhljShipNumFontSrc, 18, {tag = 88,anchorCcp = ccp(1, 0),zorder = 9})
        
        local selImg = v.isHM and "ac_lhlj_hm_sel.png"  or "ac_lhlj_hm_ship_sel.png"
        local select = G_addSp(node,getCenterPoint(node),selImg,{flipX = v.isFlipX,anchorCcp = ccp(0.5,0.5)})
        select:setVisible(false)
        ship_icon:setVisible(false)
        self.shipEquipArr[k] = {sel = select,icon = ship_icon,eq_bg = eq_bg,lv_lb = level_lb}
        self:refreshOneShip(k)
    end

    local clickAccessory = function (t1,t2,tag)
        local data = self.vo.used["e" ..tag]
        if not data then
            return
        end
        local params = {
            data = data,
            pos = tag,
        }
        acLhljBoxVoApi:showEquipDetailSD(self.layerNum,params)
    end

    --配件列表
    local accessoryCfg = acLhljBoxCfg.accessoryCfg 
    for k,v in pairs(accessoryCfg) do
        local size = v.eqBgType == 1 and CCSizeMake(84, 77) or CCSizeMake(68, 77)
        local y = G_SH - v.pos.y 
        local node = G_addNode(self.equipLayer,ccp(v.pos.x,G_isIPad(y + ipadOffsetY,y)),{zorder= 1,size = size, anchorCcp = ccp(0.5,0.5)})
        local eq_bg = G_addSp(node,getCenterPoint(node),v.unLockImg,{clickWait = true,tag = tonumber(k),layerNum = self.layerNum,callFun = clickAccessory,anchorCcp = ccp(0.5,0.5)})
        local lx = v.isFlipX and 23 or 2
        -- local level_lb = G_addLb(node,ccp(G_getW(node) - lx,0),"lv.15",G_getLS(18,18),{bold = true,anchorCcp = ccp(1,0)}) 
        
        local level_lb = G_addBMLb(node,ccp(G_getW(node) - lx,2),88, G_LhljShipNumFontSrc, 18, {scale = 0.7,tag = 88,anchorCcp = ccp(1, 0),zorder = 9})
        
        local pj_icon = G_addSp(node,ccp(G_getW(node) / 2,G_getH(node) /2 + 10),v.unLockImg,{scale = 0.45,tag = tonumber(k),anchorCcp = ccp(0.5,0.5)})
        self.accessoryArr[k] = {icon = pj_icon,eq_bg = eq_bg,lv_lb = level_lb}
        self:refreshOneAccessory(k,v)
    end
end 

function acLhljBoxMainDialog:setShipSelSp(index,able)
    local value = self.shipEquipArr[index]
    if value and value.sel then
        value.sel:setVisible(able)
    end
    for k,v in pairs(self.shipEquipArr) do
        if k ~= index and v.sel then
            v.sel:setVisible(false)
        end
    end
end

function acLhljBoxMainDialog:refreshAllEquip()
    local equipCfg = acLhljBoxCfg.equipCfg 
    for k,v in pairs(equipCfg) do
        self:refreshOneShip(k)
    end
end

--[1] 是装备名字 [2] 是等级 [3] 是品质 [4]是属性
function acLhljBoxMainDialog:refreshOneShip(index)
    if not index then return end
    local value = self.shipEquipArr[index]
    local data = self.vo.used["s" ..index]
    if index == 7 then
        local info = acLhljBoxVoApi:getPlaneInfoTbByIdx()
        data = {
            acLhljBoxVoApi:getEquipAirshipId(),
            info.lv,
            info.quality,
            }
        value.lv_lb:setVisible(true)
        value.lv_lb:setString("lv"..data[2])
        value.icon:setVisible(true)
        if not acLhljBoxVoApi:isFuncOpen(2) then  
            value.lv_lb:setVisible(false)
            G_changeSprite(value.icon,"ac_lhlj_plane_bkg_gray.png") 
        else
            G_changeSprite(value.icon,acLhljBoxVoApi:getPlaneUiById(data[1]))
            G_changeSprite(value.eq_bg,"ac_lhlj_ship_bg" ..data[3] .. ".png") 
        end
        return
    elseif index == 8 then
        data = acLhljBoxVoApi:getEquipedHMData()
    end
    local cfg = acLhljBoxCfg.equipCfg[index]
    value.icon:setVisible(data and true or false)
    if data then
        value.eq_bg:setFlipX(cfg.isFlipX)
        value.lv_lb:setString(data[3] or 0)
        G_changeSprite(value.icon,acLhljBoxVoApi:getShipPic(data[1]))
        G_changeSprite(value.eq_bg,acLhljBoxVoApi:getEquipQuaityBg(index,data[1]))
    else
        G_changeSprite(value.eq_bg,cfg.unLockImg)
        -- value.sel:setFlipX(false)
        value.eq_bg:setFlipX(false)
        value.lv_lb:setString(0)
    end
    value.lv_lb:setVisible(data and true or false)
    value.sel:setFlipX(cfg.isFlipX)
    self:refreshOneShipAni(index)

    if index == 8 then      --航母隐藏数量
        value.lv_lb:setVisible(false)
    end
end


function acLhljBoxMainDialog:refreshOneShipAni(index)
    if not index then return end
    local value = self.shipAniArr[index]
    if not value then return end
    local data = self.vo.used["s" ..index]
    local cfg = acLhljBoxCfg.shipAniCfg[index]
    if cfg.isHM then
        data = acLhljBoxVoApi:getEquipedHMData()
        if data then
            local pos = acLhljBoxCfg.hmshPos[data[1]]
            if pos then
                value.xsh_ani:setPosition(pos)
            end
        end
    end
    value.node:setVisible(data and true or false)
    if data then
        G_changeSprite(value.icon,acLhljBoxVoApi:getShipPic(data[1]))
    end
end
--刷新所有配件
function acLhljBoxMainDialog:refreshAllAccessory()
    local accessoryCfg = acLhljBoxCfg.accessoryCfg 
    for k,v in pairs(accessoryCfg) do
        self:refreshOneAccessory(k)
    end
end


--[1] 是装备名字 [2] 是等级 [3] 是品质 [4]是属性
function acLhljBoxMainDialog:refreshOneAccessory(index)
    if not index then return end
    local value = self.accessoryArr[index]
    local data = self.vo.used["e" ..index]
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

function acLhljBoxMainDialog:showChangeEquipNode()
    if self:isClosed() or self.isExit then
        do return end
    end
    if not acLhljBoxVoApi:isHasLastLotteryEquip() then  
        return 
    end
    local zolder = 6
    local changeEquipNode
    if self.vo.lastlottery[1].isShip then
        changeEquipNode = acLhljBoxVoApi:showAddShipNode(zolder,self) 
    else
        changeEquipNode = acLhljBoxVoApi:showChangeEquipNode(zolder,self) 
    end
    sceneGame:addChild(changeEquipNode,zolder)
end 

--船坞动画
function acLhljBoxMainDialog:initDockAniNode()
    --330 910
    if self.dockAniLayer and  G_isNull(self.dockAniLayer) == false then
        self.dockAniLayer:removeFromParentAndCleanup(true)
        self.dockAniLayer = nil
    end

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
        if(crazyTankGuideMgr.isGuiding and crazyTankGuideMgr.curStep and G_table_contains(self.drawArr,crazyTankGuideMgr.curStep))then
            crazyTankGuideMgr:hidingGuild()
            self.drawArr = G_table_remove(self.drawArr,crazyTankGuideMgr.curStep)
        end
        local isAuto = acLhljBoxVoApi:isAutoLottery()   --如果在自动开箱
        if isAuto then
            acLhljBoxVoApi:setAutoLotteryStatus(false)
            G_showTipsDialog(getlocal("ac_lhlj_autostoptip"))
            do return end
        end

        if acLhljBoxVoApi:isHasLastLotteryEquip() then       --展示未处理的装备
            -- self:showChangeEquipNode()
            return
        end

        local num = acLhljBoxVoApi:getResourceNum("p1")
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

    if acLhljBoxVoApi:isHasLastLotteryEquip() then
        self:setShowTreasureBoxSp()
    end

    local function refreshUI()
        -- 刷新带兵量
        if self.troopsNumLb and G_isNull(self.troopsNumLb) == false then
            local tNum = acLhljBoxVoApi:getTroopsNum()
            self.troopsNumLb:setString(tNum)
        end
    end

    local clickBoxLv = function ( ... )
        if not self:checkFuncOpen(16) then
            do return end
        end
        if(crazyTankGuideMgr.isGuiding and crazyTankGuideMgr.curStep and crazyTankGuideMgr.curStep==348)then
            crazyTankGuideMgr:toNextStep()
        end
        acLhljBoxVoApi:showBoxUpSD(self.layerNum, nil, refreshUI)
        -- acLhljBoxVoApi:showBattleResult(self.layerNum) --showChapterSD
        -- acLhljBoxVoApi:showChapterSD(self.layerNum)
        -- acLhljBoxVoApi:showBossSD(self.layerNum)
    end

    --宝箱等级和自动开箱
    local boxLv_sp = G_addSp(self.bgLayer,ccp(207,G_isIphoneX() and 133 or 19),"ac_lhlj_box_level_f.png",{clickWait = true,callFun = clickBoxLv,layerNum = self.layerNum,anchorCcp = ccp(0,0)})
    local auto_lb = G_addLb(boxLv_sp,ccp(G_getW(boxLv_sp) /2,G_getH(boxLv_sp) - 7),self.vo.boxlv,22,{fColor = ccc3(37,57,64),anchorCcp = ccp(0.5,1)})
    self.box_auto_lb = auto_lb
    self.boxLv_sp = boxLv_sp

    local clickBoxAuto = function ()
        if not self:checkFuncOpen(11) then
            do return end
        end
        if(crazyTankGuideMgr.isGuiding and crazyTankGuideMgr.curStep and crazyTankGuideMgr.curStep==347)then
            crazyTankGuideMgr:toNextStep()
        end
        acLhljBoxVoApi:showBoxAutoSD(self.layerNum)
    end

    local boxAuto_sf = G_addSp(self.bgLayer,ccp(289,G_isIphoneX() and 144 or 30),"ac_lhlj_auto_f.png",{anchorCcp = ccp(0,0)})
    local boxAuto_btn = G_addSp(boxAuto_sf,ccp(8,G_getH(boxAuto_sf) / 2),"ac_lhlj_auto.png",{clickWait = true,callFun = clickBoxAuto,layerNum = self.layerNum,anchorCcp = ccp(1,0.5)})
    local boxNum_lb = G_addLb(boxAuto_sf,ccp(G_getW(boxAuto_sf) /2,G_getH(boxAuto_sf) / 2),self.vo.boxlv,22,{anchorCcp = ccp(0.5,0.5)})
    self.box_num_lb = boxNum_lb
    self.boxAuto_sf = boxAuto_sf
    self.boxAuto_btn = boxAuto_btn
    self:refreshBoxNumAndAutoLevel()
end 

--刷新宝箱数量和自动开箱等级
function acLhljBoxMainDialog:refreshBoxNumAndAutoLevel()
    self.box_num_lb:setString(acLhljBoxVoApi:getResourceNum("p1"))
    self.box_auto_lb:setString(self.vo.boxlv)
end
--抽奖动画
function acLhljBoxMainDialog:showDrawAni(idx,callback)
    self.sp_color:stopAllActions()
    if not acLhljBoxVoApi:isHasLastLotteryEquip() then
        do return end
    end

    self:showXlb1()
    local a,ansIdx = acLhljBoxVoApi:getLotteryPicAndQuaity(self.equipIndex)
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
            if not acLhljBoxVoApi:isAutoLottery() then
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

function acLhljBoxMainDialog:setShowTreasureBoxSp()
    if not acLhljBoxVoApi:isHasLastLotteryEquip() then  
        return 
    end
    local epic,quaity = acLhljBoxVoApi:getLotteryPicAndQuaity(self.equipIndex)
    self.treasureBoxSp:setVisible(true)
    self.treasureBoxSp:setScale(1)
    G_changeSprite(self.treasureBoxSp,epic)  --GL_SRC_ALPHA,GL_ONE
    
    -- G_changeSprite(self.treasureBoxSp,"ac_lhlj_ship_a10001.png")
    G_addOneEff(self.treasureNode,getCenterPoint(self.treasureNode), 10, "ac_lhlj_draw_eff_color" ..quaity .."_", {scale = 0.8,blendInfo = {GL_SRC_ALPHA, GL_ONE},delay = 0.1,  isblend = true, scale = 1.5})
end

function acLhljBoxMainDialog:setHideTreasureBoxSp()
    -- if not acLhljBoxVoApi:isHasLastLotteryEquip() then
        self.treasureBoxSp:setVisible(false)
        self.treasureBoxSp:setScale(0)
        if self.treasureNode then
            self.treasureNode:removeAllChildrenWithCleanup(true)
        end
    -- end
end

function acLhljBoxMainDialog:playTreasureBoxLotteryRewardsAnim(rewards)
    math.randomseed(string.sub(string.reverse(tostring(os.time())), 1, 7))
    -- rewards = {lhlj={{p2 = 6,index = 1},{p7 = 6,index = 2}}}
    local rewardList = FormatItem(rewards)
    for k, v in pairs(rewardList) do
        self:randomRewardJump(v.num, v.type, v.key)
    end
end

--金币动画
function acLhljBoxMainDialog:randomRewardJump(rnum, rtype, rkey)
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

        if rtype == "lhlj" and rkey == "p7" then      --经验
            self:doEXPAnim(v, rtype, rkey, pv, rnum)
            playProAni = true
        elseif rtype == "lhlj" and rkey == "p2" then  --金币 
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
        if rtype == "lhlj" and (rkey == "p2" or rkey == "p7") then
            self:playNumAni(rkey, rnum)
        end
    end))
    self.bgLayer:runAction(CCSequence:create(arr))
end


function acLhljBoxMainDialog:playNumAni(rkey, rnum)
    local numPos
    if rkey == "p7" then
        numPos = ccp(280,G_SH - 67)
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

function acLhljBoxMainDialog:doCoinAnim(rnum, rtype, rkey, rposx)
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

    local rpic = "ac_lhlj_item_p2.png"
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

function acLhljBoxMainDialog:doEXPAnim(rnum, rtype, rkey, rposx)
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

function acLhljBoxMainDialog:doRewardRandomJumpAnim(rnum, rtype, rkey, rposx)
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

    local rpic = string.format("crazytank_%s.png", rkey)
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

function acLhljBoxMainDialog:checkCanAutoLottery()
    self.vo = acLhljBoxVoApi:getVo()

    local bn = self.auto.bn or 1

    if acLhljBoxVoApi:getResourceNum("p1") < bn then
        G_showTipsDialog(getlocal("ac_lhlj_boxnull"))
        return false
    end

    if self.vo.lastlottery and next(self.vo.lastlottery) then
        G_showTipsDialog(getlocal("ac_lhlj_notautotip"))
        return false
    end

    if self.auto.tz == 1 then
        local p1num, p1max = acLhljBoxVoApi:getResourceNum("p4"), acLhljBoxVoApi:getpkpropMax()
        if p1num >= p1max then --委托挑战券数量已达上限
            G_showTipsDialog(getlocal("crazytank_pkpropfull"))
            return false
        end
    end

    return true
end

function acLhljBoxMainDialog:doTreasureBoxLottery()
    if self:isClosed() then
        do return end
    end
    local num, eq, ew = 1, nil, 1
    local auto = nil
    if acLhljBoxVoApi:isAutoLottery() then
        if not self.auto then
            self.auto = acLhljBoxVoApi:getTreasureBoxAutoLotterySettings()
        end
        auto = self.auto
        num = auto.bn --一次性开启宝箱的数量
        eq = auto.eq --委托装备品质
        ew = auto.ew --被替换装备处理方式
    end
    self.vo = acLhljBoxVoApi:getVo()
    
    if acLhljBoxVoApi:getResourceNum("p1") < num then
        G_showTipsDialog(getlocal("ac_lhlj_boxnull"))

        acLhljBoxVoApi:setAutoLotteryStatus(false)

        -- self:removeChilunAutoAnim()
        self.isClick = true
        do return end
    end

    self.openBoxTime = G_getCurDeviceMillTime()
    acLhljBoxVoApi:sockRequest("box.lottery", {num = num, eq = eq}, function (data)
        if self:isClosed() then
            do return end
        end
        self:refreshBoxNumAndAutoLevel()    --刷新宝箱数量

        if data.reward and next(data.reward) then
            local rewardList = FormatItem(data.reward)
            G_showRewardTip(rewardList)
        end

        self.vo = acLhljBoxVoApi:getVo()

        -- local lotteryQuality = self.vo.lastlottery and self.vo.lastlottery[1] and acLhljBoxVoApi:getEquipQuality(self.vo.lastlottery[1]) or nil
        -- eventDispatcher:dispatchEvent("crazytank.JFActive.refresh")

        self:playTreasureBoxOpenAnim()
    end,nil,function() self.isClick = true end)
end

function acLhljBoxMainDialog:playTreasureBoxOpenAnim()
    self:initTreasureBoxOpenAnim()
    self.ship:setVisible(true)
    self.ship_sbw:setVisible(true)
    G_DelayTime(self.bgLayer,function ( ... )
        self:showDrawAni(1)
    end,0.5)
end

function acLhljBoxMainDialog:checkEndOpenBox()
    if self:isClosed() then
        do return end
    end

    if acLhljBoxVoApi:isAutoLottery() then
        local callback = function (data)
            -- self:setHideTreasureBoxSp()
            G_showTipsDialog(getlocal("ac_lhlj_ship_add_tips"))
            self.isClick = true
            self.equipIndex = 1 
            self:playTreasureBoxLotteryRewardsAnim(data.reward)
            self:refreshTopView()
            if acLhljBoxVoApi:isAutoLottery() then
                self:doTreasureBoxLottery()
            end
        end
        if self.vo.lastlottery[1].isShip then  --如果是战舰
            -- self:moveShipBezier() 改成一次多出个
            self:setHideTreasureBoxSp()
            local delay = 0.3
            local tempLastlottery = G_clone(self.vo.lastlottery)
            local max = SizeOfTable(tempLastlottery)
            local epic1,quaity1 = acLhljBoxVoApi:getLotteryPicAndQuaity(1,tempLastlottery[1])
            acLhljBoxVoApi:sockRequest("equip.addShip", {}, function (data)
                G_addOneEff(self.treasureNode,getCenterPoint(self.treasureNode), 10, "ac_lhlj_draw_eff_color" ..quaity1 .."_", {scale = 0.8,blendInfo = {GL_SRC_ALPHA, GL_ONE},delay = 0.1,  isblend = true, scale = 1.5})
                for k,v in pairs(tempLastlottery) do
                    G_DelayTime(self.bgLayer,function ( ... )
                        local epic,quaity = acLhljBoxVoApi:getLotteryPicAndQuaity(k,v)
                        local sp  = G_addSp(self.boxTopSp,ccp(G_getW(self.boxTopSp) / 2 - 30,G_getH(self.boxBottomSp) / 2 - 4),epic,{anchorCcp = ccp(0.5,0.5)})
                        local ptb1 = {node = sp}
                        if k >= max then
                            ptb1.callback = callback
                            ptb1.reward =data
                        end
                        self:moveShipBezierAll(ptb1)
                    end,k * delay - delay)
                end
            end)
            return             
        end
        local able,state = acLhljBoxVoApi:isAutoFinished()
        if able then
            if state and state == 999 then  --挑战券满了停止的自动开箱
                G_showTipsDialog(getlocal("crazytank_pkpropfull"))
                acLhljBoxVoApi:setAutoLotteryStatus(false)
            else
                self:showChangeEquipNode()
            end
            -- if acLhljBoxVoApi:getShowedDialogCount() <= 0 and (not self:isClosed()) then
            --     self:showLotteryEquipCompareDetailView(self.layerNum + 1)
            -- else
                
            -- end
           
            -- G_showTipsDialog(getlocal("ac_lhlj_autostoptip"))
        else
            if not self:isClosed() then
                acLhljBoxVoApi:sockRequest("equip.sale", {}, function (data)
                    self.vo = acLhljBoxVoApi:getVo()
                    if data.reward then
                        self:playTreasureBoxLotteryRewardsAnim(data.reward)
                    end
                    self:refreshTopView()
                    G_DelayTime(self.bgLayer,function ( ... )
                        self:setHideTreasureBoxSp()
                        if acLhljBoxVoApi:isAutoLottery() then
                            self:doTreasureBoxLottery()
                        end
                    end,0.35)
                end)
            end
        end
    end
end

function acLhljBoxMainDialog:showXlb1()
    local xlb_ac2 = G_getImageSequenceAnimate("ac_lhlj_dock_eff_xlb",6,9,0.1)
    local xlb_seq = G_getActionSequence({xlb_ac2})
    self.xlb:runAction(xlb_seq)

    local xlbg_ac3 = G_getImageSequenceAnimate("ac_lhlj_dock_eff_xlbg",1,4,0.1)
    local xlbg_seq = G_getActionSequence({xlbg_ac3})
    self.xlbg:runAction(xlbg_seq)
end

function acLhljBoxMainDialog:showXlb2()
    local xlb_ac3 = G_getImageSequenceAnimate("ac_lhlj_dock_eff_xlb",10,10,0.1)
    local xlb_ac4 = G_getImageSequenceAnimate("ac_lhlj_dock_eff_xlb",1,1,0.1)
    local xlb_seq1 = G_getActionSequence({xlb_ac3,xlb_ac4})
    self.xlb:runAction(xlb_seq1)

    local xlbg_ac1 = G_getImageSequenceAnimate("ac_lhlj_dock_eff_xlbg",10,10,0.1)
    local xlbg_seq1 = G_getActionSequence({xlbg_ac1})
    self.xlbg:runAction(xlbg_seq1)
end

function acLhljBoxMainDialog:initTreasureBoxOpenAnim()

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
function acLhljBoxMainDialog:initTaskNode()
    if self.taskNode and  G_isNull(self.taskNode) == false then
        self.taskRdIcon = nil
        self.taskNode:removeFromParentAndCleanup(true)
        self.taskNode = nil
    end

    if acLhljBoxVoApi:isMainTaskFinished() then
        do return end
    end

    local mw,mh = 249,61
    local taskNode = CCNode:create()
    taskNode:setAnchorPoint(ccp(0,0))
    taskNode:setPosition(ccp(0,308))
    taskNode:setContentSize(CCSizeMake(mw, mh))
    self.taskNode = taskNode
    self.bgLayer:addChild(taskNode,10)

    self.taskNode:setPositionY(self.bottom:getPositionY() - G_getH(self.bottom) - mh)
    -- local  arr = {351,352,359,366,369}
    local clickTask = function ( ... )
        if(crazyTankGuideMgr.isGuiding and crazyTankGuideMgr.curStep and G_table_contains(self.taskArr,crazyTankGuideMgr.curStep))then
            crazyTankGuideMgr:hidingGuild()
            self.taskArr = G_table_remove(self.taskArr,crazyTankGuideMgr.curStep)
        end
        if(crazyTankGuideMgr.isGuiding and crazyTankGuideMgr.curStep and crazyTankGuideMgr.curStep == 369) then
            crazyTankGuideMgr:toNextStep()
        end
        local haveReward, curTaskCfg = acLhljBoxVoApi:haveTaskReward()
        if not haveReward then

        else
            acLhljBoxVoApi:sockRequest("task.reward", {}, function (data)

                -- G_dadian2("crazytankTask" .. tostring(taskId), 1)
                local taskId, finishedNum = self.vo.task[1] or 1, self.vo.task[2] or 0
                if self:isClosed() then
                    do return end
                end
    
                if data.reward then
                    self:moveTaskRewardBezier(data.reward)
                end
                self.mainBtnCtrl:refreshBtnList()
                --以下引导是有次序关系的
                if not crazyTankGuideMgr:checkGuide(339) then
                    crazyTankGuideMgr:setGuideStepField(340,self.shipEquipArr[1].eq_bg)
                    crazyTankGuideMgr:showGuide(339)
                elseif not crazyTankGuideMgr:checkGuide(353) then
                    crazyTankGuideMgr:setGuideStepField(353,self.dockClickSp)
                    crazyTankGuideMgr:showGuide(353)
                elseif not crazyTankGuideMgr:checkGuide(360) then
                    crazyTankGuideMgr:setGuideStepField(360,self.dockClickSp)
                    crazyTankGuideMgr:showGuide(360)
                elseif taskId == 8 and not crazyTankGuideMgr:checkGuide(370) then  --t7任务完成之后的引导
                    crazyTankGuideMgr:showGuide(370)
                else
                    self:showTaskUnLockGuide()  
                end
            end)
        end
    end

    local tbg = G_addSp(taskNode, ccp(0,0), "ac_lhlj_task_f.png", {clickWait = true,layerNum = self.layerNum,callFun = clickTask,anchorCcp=ccp(0,0)})
    self.task_bg = tbg
    local rdIcon = G_addSp(taskNode, ccp(0,mh / 2), "ac_lhlj_item_p1.png", {scale = 0.8,anchorCcp=ccp(0,0.5)})

    local taskName = G_addWrapLb(taskNode, ccp(80,mh / 2),"提升等级至100级",G_getLS(18,16), 257, {childNum = 1,anchorCcp=ccp(0,0.5), lbType="left"})
   
    self.taskName = taskName
    self.taskRdIcon = rdIcon

    self:refreshTaskNode()
end 


function acLhljBoxMainDialog:refreshTaskNode()
    if acLhljBoxVoApi:isMainTaskFinished() then
        if self.taskNode and  G_isNull(self.taskNode) == false then
            self.taskRdIcon = nil
            self.taskNode:removeFromParentAndCleanup(true)
            self.taskNode = nil
        end
        do return end
    end

    local taskId, finishedNum = self.vo.task[1] or 1, self.vo.task[2] or 0

    local taskCfg = acLhljBoxVoApi:getTaskCfg(taskId)

    local nameLbColor = finishedNum >= taskCfg.p1 and ccc3(14,249,124) or ccc3(255, 255, 255)

    local num = taskCfg.p1
    if taskCfg.type == "cg2" or taskCfg.type == "cg3" then
        num = 1
    end
    local taskStr = acLhljBoxVoApi:getTaskDescById(taskId).." "..string.format("(%d/%d)", finishedNum, num)
    self.taskName:setString(taskStr)
    self.taskName:setColor(nameLbColor)

    local reward = FormatItem(taskCfg.re)[1]
    G_changeSprite(self.taskRdIcon,reward.pic)
end


function acLhljBoxMainDialog:showCloudMove()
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

function acLhljBoxMainDialog:moveTaskRewardBezier(rewardTb,callBack)
    local reward = FormatItem(rewardTb)[1]
    local node = nil
    if reward.key == "p1" then
        node = self.boxAuto_sf
    elseif reward.key == "p3" then
        node = self.boxLv_sp
    elseif reward.key == "p4" then
        node = self.mainBtnCtrl:getBtnByTag(1111)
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

function acLhljBoxMainDialog:moveShipBezier(callBack,delay)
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

            for k,v in pairs(acLhljBoxCfg.addShipAfterGuide) do
                if not crazyTankGuideMgr:checkGuide(v) and crazyTankGuideMgr:checkGuide(k) then
                    crazyTankGuideMgr:setGuideStepField(v,self.task_bg)
                    crazyTankGuideMgr:showGuide(v)
                    break
                end
            end
        else
            self.equipIndex = self.equipIndex + 1
            self:setHideTreasureBoxSp()
            if self.equipIndex > SizeOfTable(self.vo.lastlottery) then
                acLhljBoxVoApi:sockRequest("equip.addShip", {}, function (data)
                    G_showTipsDialog(getlocal("ac_lhlj_ship_add_tips"))
                    self.isClick = true
                    self.equipIndex = 1 
                    self:playTreasureBoxLotteryRewardsAnim(data.reward)
                    self:refreshTopView()
                    if acLhljBoxVoApi:isAutoLottery() then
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

--连续多个入港
function acLhljBoxMainDialog:moveShipBezierAll(ptb)
    -- sp:setOpacity(0)
    local sp = ptb.node
    local worldPos = self.open_jg:convertToWorldSpace(ccp(0,0));
    local localPos = sp:getParent():convertToNodeSpace(worldPos);
    local x = -165

    local childNode = {x = G_getPx(sp),y = G_getPy(sp)}

    local arr = CCArray:create()
    local bezier1 = ccBezierConfig()
    bezier1.controlPoint_1 = ccp(x + childNode.x, childNode.y)
    bezier1.controlPoint_2 =ccp(x + localPos.x, localPos.y)
    bezier1.endPosition =ccp(localPos.x, localPos.y)
    
    local dt = 0.15
    arr:addObject(CCDelayTime:create(dt))
    arr:addObject(CCCallFunc:create(function (...)
        -- sp:setOpacity(255)
    end))
    arr:addObject(CCEaseSineInOut:create(CCBezierTo:create(0.4, bezier1)))
    local fdar = {0.15, 0.2, 0.25, 0.3}

    arr:addObject(CCFadeOut:create(fdar[math.random(1, #fdar)]))
    arr:addObject(CCCallFunc:create(function (...)
        if ptb.callback then
            ptb.callback(ptb.reward)
            if self.treasureNode then
                self.treasureNode:removeAllChildrenWithCleanup(true)
            end
        end
        if ptb.noRemove then
            self.treasureBoxSp:setVisible(false)
            self.treasureBoxSp:setScale(0)
        else
            sp:removeFromParentAndCleanup(true)
            sp = nil
        end
       
    end))

    sp:runAction(CCSequence:create(arr))
end

--原地位移
function acLhljBoxMainDialog:showShipMove(sp,time)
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

function acLhljBoxMainDialog:playChangeShipEff(index)
    local node = self.shipAniArr[index].node
    if node then
        G_addOneEff(node, ccp(85,95),15, "ac_lhlj_ship_qh_eff_", {isOne = true,blendInfo={GL_SRC_ALPHA,GL_ONE},anchorCcp=ccp(0.5,0.5), delay = 1 / 15})
    end
end

function acLhljBoxMainDialog:checkFuncOpen(fid)
    local flag, unlockTaskId = acLhljBoxVoApi:isFuncOpen(fid)
    if not flag then
        if unlockTaskId then
            local task = acLhljBoxVoApi:getCurTask()
            local id = acLhljBoxVoApi:getTaskCfg(task[1]).id
            G_showTipsDialog(getlocal("crazytank_funcopen_tip", {unlockTaskId - id + 1}))
        else
            G_showTipsDialog(getlocal("ac_kxz_unlock_tips"))
        end
    end

    return flag
end


function acLhljBoxMainDialog:isClosed()
    if self.bgLayer == nil or tolua.cast(self.bgLayer, "CCLayer") == nil then
        return true
    end
    return false
end


function acLhljBoxMainDialog:tick()
    if self.mainBtnCtrl and self.mainBtnCtrl.tick then
        self.mainBtnCtrl:tick()
    end
    -- local count = acLhljBoxVoApi:getShowedDialogCount()
    -- local able1 = crazyTankGuideMgr.isGuiding
    -- local able2 = crazyTankGuideMgr:checkGuide(330)
    -- if count == 0 and (not able1) and able2 then --330是保证第一阶段引导走完了
    --     local taskId, finishedNum = self.vo.task[1] or 1, self.vo.task[2] or 0
    --     local taskCfg = acLhljBoxVoApi:getTaskCfg(taskId)
    --     if taskId <= 4 then
    --         if base.setWaitTime and base.setWaitTime > self.mainTankTime then
    --             self.mainTankTime = base.setWaitTime 
    --         end
    --         local time = G_getCurDeviceMillTime() - self.mainTankTime
    --         if time > 3000 and self.task_bg then
    --             if taskId == 20 then

    --             else
    --                 for k,v in ipairs(self.drawArr) do
    --                     if not crazyTankGuideMgr:checkGuide(v) then
    --                         crazyTankGuideMgr:setGuideStepField(351,self.task_bg)
    --                         crazyTankGuideMgr:showGuide(351)
    --                         self.mainTankTime = G_getCurDeviceMillTime()
    --                         break
    --                     end
    --                 end
    --             end
    --         end
    --     end
    -- end
end

function acLhljBoxMainDialog:setGuideNode()
    local arr = {
        --点击航母入口
        {gid = 332,node = self.shipEquipArr[8].eq_bg},
        --点击抽奖 第一次出船
        {gid = 337,node = self.dockClickSp},
        --指引领取任务t1奖励
        {gid = 351,node = self.task_bg},
        --点击1号战舰入口
        {gid = 340,node = self.shipEquipArr[1].eq_bg},
        --指引领取任务t1奖励
        {gid = 352,node = self.task_bg},
        --点击抽奖
        {gid = 353,node = self.dockClickSp},
        --点击抽奖
        {gid = 355,node = self.dockClickSp},
        --点击抽奖
        -- {gid = 357,node = self.dockClickSp},
        --指引领取任务t1奖励
        {gid = 359,node = self.task_bg}, 
        --点击抽奖
        {gid = 360,node = self.dockClickSp},
        --点击抽奖
        -- {gid = 362,node = self.dockClickSp},
        --点击抽奖
        -- {gid = 364,node = self.dockClickSp},
        --指引领取任务t1奖励
        {gid = 366,node = self.task_bg},
        --指引领取任务t1奖励
        {gid = 369,node = self.task_bg},
    }

    for k, v in pairs(arr) do
        if not crazyTankGuideMgr:checkGuide(v.gid) then
            if v.gid and v.node then
                crazyTankGuideMgr:setGuideStepField(v.gid,v.node,true)
            end
        end
    end
end


--解锁模块主动触发的引导
function acLhljBoxMainDialog:showTaskUnLockGuide()
    -- func2  飞机解锁 other_guide_tip_343='报告指挥官,空军请求加入战斗',
    -- func3  关卡 other_guide_tip_344='指挥官,航空母舰战斗群初步准备完毕,出发迎击吧',
    -- func4  海德拉boss other_guide_tip_345='更大的危机,海德拉来袭',
    -- func9  竞技场（军事演习） other_guide_tip_346='与别的指挥官切磋一下',
    -- func11  自动开箱 other_guide_tip_347='指挥官,请让工人来帮你自动建造战舰吧',
    -- func16  宝箱升级引导 other_guide_tip_348='升级船坞,我们将会获得更高级的战舰与航母配件',
    -- func19  2号位解锁 other_guide_tip_349='恭喜解锁2号位,指挥官,我们上阵更多的战舰吧',
   
    local guideArr = {                                      
        {fid = 2,gid = 343,node = self.shipEquipArr[7].eq_bg},            --飞机
        {fid = 3,gid = 344,node = self.mainBtnCtrl:getBtnByTag(2222)},    --关卡
        {fid = 4,gid = 345,node = self.mainBtnCtrl:getBtnByTag(3333)},    --boss
        {fid = 9,gid = 346,node = self.mainBtnCtrl:getBtnByTag(1111)},    --竞技场
        {fid = 11,gid = 347,node = self.boxAuto_btn},   --自动开箱
        {fid = 16,gid = 348,node = self.boxLv_sp},   --宝箱升级
        {fid = 19,gid = 349,node = self.shipEquipArr[2].eq_bg},   --2号位
        -- {fid = 20,gid = 371,node = self.shipEquipArr[3].eq_bg},   --3号位
        -- {fid = 21,gid = 372,node = self.shipEquipArr[4].eq_bg},   --4号位
        -- {fid = 22,gid = 373,node = self.shipEquipArr[5].eq_bg},   --5号位
        -- {fid = 23,gid = 374,node = self.shipEquipArr[6].eq_bg},   --6号位
    }
    for k,v in pairs(guideArr) do
        if acLhljBoxVoApi:isFuncOpen(v.fid) then
            if not crazyTankGuideMgr:checkGuide(v.gid) then
                if v.node then
                    crazyTankGuideMgr:setGuideStepField(v.gid,v.node)
                    crazyTankGuideMgr:showGuide(v.gid)
                    break
                end
            end
        end
    end
end