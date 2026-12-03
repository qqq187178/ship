-- --营救行动 选择界面 (船、buff、将领)已用
acYjxdSelectDialog = commonDialog:new()

function acYjxdSelectDialog:new()
    local nc={}
    setmetatable(nc, self)
    self.__index=self

    self.bgLayer = nil
    self.layerNum = nil 
    self.allBgs = {}
    self.allBtns = {}
    G_ap("public/acYjxd/acYjxdPlist3")
    return nc
end 

function acYjxdSelectDialog:initTableView()
    self:initTitle()
    local vo = acYjxdVoApi:getAcVo()
    local cfg = vo.acCfg
    if vo.selectNum and  vo.selectNum == 0  then
        require "luascript/script/game/scene/gamedialog/activityAndNote/acYjxdMainTipSmallDialog"
        local sDialog = acYjxdMainTipSmallDialog:new()
        sDialog:init(self.layerNum + 1)
    end
end

function acYjxdSelectDialog:initTitle()
    if self.panelLineBg then
        self.panelLineBg:setVisible(false)
    end

    local vo = acYjxdVoApi:getAcVo()
    local cfg = vo.acCfg

    self.bkg = G_addSp_noPlist(self.bgLayer, "public/acYjxd/ac_yjxd_other_bg.jpg", ccp(G_VisibleSizeWidth*0.5,G_VisibleSizeHeight - 80), {anchorCcp=ccp(0.5,1), childNum=2})
    self.bkgW= self.bkg:getContentSize().width
    self.bkgH= self.bkg:getContentSize().height

    self:addMainContent()

end

function acYjxdSelectDialog:updateUI()
    local vo = acYjxdVoApi:getAcVo()
    local cfg = vo.acCfg
end

function acYjxdSelectDialog:addMainContent()
    local vo = acYjxdVoApi:getAcVo()
    local cfg = vo.acCfg
     -- 上面三个东西
     for i = 1, 3 do
        local posx = 120
        if i == 2 then
            posx = 320
        elseif  i == 3 then
            posx = 520
        end
        local shipCfg = vo.showShip[i]
        local bgsp = G_addSp(self.bkg, ccp(posx, self.bkgH/ 2 + 200), "ac_yjxd_quality_"..cfg.shipList[shipCfg].quality..".png", {anchorCcp=ccp(0.5, 0.5)})
        self.allBgs[i] = bgsp
        --去掉头
        local tid = tonumber(RemoveFirstChar(cfg.shipList[shipCfg].ship))
        local shipTb = tankCfg[tid]
        --读取配置
        tid = GetTankOrderByTankId(tid)
        local path = "boatImage/pressedPkg/newBoat/boat"..tid.."Image"
        G_ap(path, 1)
        local shipsp = tankVoApi:getFleetPicSp(cfg.shipList[shipCfg].ship, nil, 3, nil, nil, true)
        bgsp:addChild(shipsp)
        shipsp:setScale(0.5)
        shipsp:setPosition(ccp(bgsp:getContentSize().width/2, bgsp:getContentSize().height/2 + 40))

        --添加船 名字
        local shipname = G_addWrapLb(bgsp, ccp(bgsp:getContentSize().width/2, 30), getlocal(shipTb.name), G_getLS(22,18), 200, {anchorCcp=ccp(0.5, 0.5), lbType="center"})
        shipname:setColor(ccc3(255, 255, 255))
        local function shipInfoCallback()
            require "luascript/script/game/scene/gamedialog/activityAndNote/acYjxdShipinfoDialog"
            local shipKey = tonumber(RemoveFirstChar(cfg.shipList[shipCfg].ship))
            acYjxdShipinfoDialog:create(nil, shipKey, self.layerNum + 1,true)
        end
        --弹出船的信息按钮
        G_addBtn(bgsp, self.layerNum, ccp(bgsp:getContentSize().width - 20 ,bgsp:getContentSize().height - 20), "", "new_info_btn.png", "new_info_btn_down.png", shipInfoCallback, {anchorCcp=ccp(0.5,0.5), childNum=2,tag = i, touchNum = 2})
        --底部信息背景
        local infoBg = G_addSp(bgsp, ccp(bgsp:getContentSize().width/2, 130), "ac_yjxd_solider_detial_lbbg.png", {anchorCcp=ccp(0.5, 0.5)})
        --两个进度条
        G_addSp(infoBg, ccp(30, 80), "ac_yjxd_shipatt.png", {anchorCcp=ccp(0.5, 0.5)})
        G_addSp(infoBg, ccp(30, 30), "ac_yjxd_shiplife.png", {anchorCcp=ccp(0.5, 0.5)})
        local proBg1 = G_addSp(infoBg, ccp(50, 70), "ac_yjxd_ship_probg.png", {anchorCcp=ccp(0, 0.5)})
        local proBg2 = G_addSp(infoBg, ccp(50, 30), "ac_yjxd_ship_probg.png", {anchorCcp=ccp(0, 0.5)})

        local pro1 =  G_addSp(infoBg, ccp(50, 70), "ac_yjxd_ship_proy.png", {anchorCcp=ccp(0, 0.5)})
        local pro2 = G_addSp(infoBg, ccp(50, 30), "ac_yjxd_ship_pror.png", {anchorCcp=ccp(0, 0.5)})
        local scale1 = shipTb.attack /cfg.MaxValue[2] 
        local scale2 = shipTb.life /cfg.MaxValue[1]
        pro1:setScaleX(scale1)   
        pro2:setScaleX(scale2)
        --两个文本
        G_addWrapLb(infoBg, ccp(50, 90), getlocal(shipTb.attack), G_getLS(18,16), 150, {anchorCcp=ccp(0, 0.5), lbType="left", fColor = ccc3(254, 246, 206)})
        G_addWrapLb(infoBg, ccp(50, 50), getlocal(shipTb.life), G_getLS(18,16), 150, {anchorCcp=ccp(0, 0.5), lbType="left", fColor = ccc3(254, 246, 206)})
        
        local function selectCallback(tag)
            for k,v in pairs(self.allBtns) do
                self.allBtns[k]:setEnabled(false)
            end
            local function selectShipCall(fn, data)
                local ret, sData = base:checkServerData(data)
                if ret == true and sData.data.yjxd then
                    acYjxdVoApi:updateData(sData.data.yjxd)
                    if vo.selectNum < 3 then
                        for k,v in pairs(self.allBgs) do
                             if  k == tag then
                                    G_addOneEff(self.bkg, ccp(self.allBgs[k]:getPosition()), 10, "ac_yjxd_xz_xz_", {startIdx = 1,isOne = true, delay = 0.1, scale = 4.2, childNum=4, blendInfo={GL_SRC_ALPHA,GL_ONE}})
                                    G_addOneEff(self.bkg, ccp(self.allBgs[k]:getPosition()), 16, "ac_yjxd_xz_bz_", {startIdx = 1,isOne = true, delay = 0.06, scale = 4.2, childNum=4, blendInfo={GL_SRC_ALPHA,GL_ONE}})
                             else

                                local delay= CCDelayTime:create(1.2)
                                local function fade()
                                    G_addOneEff(self.bkg, ccp(self.allBgs[k]:getPosition()), 10, "ac_yjxd_xz_xs_", {startIdx = 1,isOne = true, delay = 0.06, scale = 4.2, childNum=4, blendInfo={GL_SRC_ALPHA,GL_ONE}})
                                end
                                local callFunc1 = CCCallFunc:create(fade)
                                local fadeOut=CCFadeOut:create(0.6)
                                local carray=CCArray:create()
                                carray:addObject(fadeOut)
                                carray:addObject(callFunc1)
                                local spawn=CCSpawn:create(carray)
                                local function allDel()
                                    self.allBgs[k]:setVisible(false)
                                    self.allBtns[k]:setVisible(false)
                                end
                                local callFunc2 = CCCallFunc:create(allDel)
                                local delay2= CCDelayTime:create(0.5)

                                local function resetall()
                                    for k,v in pairs(self.allBgs) do
                                        self.allBgs[k] = nil
                                    end
                                    for k,v in pairs(self.allBtns) do
                                        self.allBtns[k] = nil
                                    end
                                    self.bkg:removeAllChildrenWithCleanup(true)
                                    self:addMainContent()
                                end
                                local callFunc3 = CCCallFunc:create(resetall)
                                self.allBgs[k]:runAction(G_getActionSequence({delay,spawn, callFunc2, delay2, callFunc3}))
                             end
                        end
                    elseif  vo.selectNum >= 3 then

                        for k,v in pairs(self.allBgs) do
                            if  k == tag then
                                   G_addOneEff(self.bkg, ccp(self.allBgs[k]:getPosition()), 10, "ac_yjxd_xz_xz_", {startIdx = 1,isOne = true, delay = 0.1, scale = 4.2, childNum=4, blendInfo={GL_SRC_ALPHA,GL_ONE}})
                                   G_addOneEff(self.bkg, ccp(self.allBgs[k]:getPosition()), 16, "ac_yjxd_xz_bz_", {startIdx = 1,isOne = true, delay = 0.06, scale = 4.2, childNum=4, blendInfo={GL_SRC_ALPHA,GL_ONE}})
                            else

                               local delay= CCDelayTime:create(1.2)
                               local function fade()
                                   G_addOneEff(self.bkg, ccp(self.allBgs[k]:getPosition()), 10, "ac_yjxd_xz_xs_", {startIdx = 1,isOne = true, delay = 0.06, scale = 4.2, childNum=4, blendInfo={GL_SRC_ALPHA,GL_ONE}})
                               end
                               local callFunc1 = CCCallFunc:create(fade)
                               local fadeOut=CCFadeOut:create(0.6)
                               local carray=CCArray:create()
                               carray:addObject(fadeOut)
                               carray:addObject(callFunc1)
                               local spawn=CCSpawn:create(carray)
                               local function allDel()
                                   self.allBgs[k]:setVisible(false)
                                   self.allBtns[k]:setVisible(false)
                               end
                               local callFunc2 = CCCallFunc:create(allDel)
                               local delay2= CCDelayTime:create(0.5)

                               local function resetall()
                                   for k,v in pairs(self.allBgs) do
                                       self.allBgs[k] = nil
                                   end
                                   for k,v in pairs(self.allBtns) do
                                       self.allBtns[k] = nil
                                   end
                                   self:close()
                                   require "luascript/script/game/scene/gamedialog/activityAndNote/acYjxdMapDialog"
                                   local td = acYjxdMapDialog:new()
                                   local dialog = td:init("panelBg.png", true, CCSizeMake(768, 800), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), nil, nil, nil, getlocal("ac_yjxd_map",{cfg.levelList[vo.themeInfo.aid].fid}), true, self.layerNum+1);
                                   sceneGame:addChild(dialog, self.layerNum + 1)
                               end
                               local callFunc3 = CCCallFunc:create(resetall)
                               self.allBgs[k]:runAction(G_getActionSequence({delay,spawn, callFunc2, delay2, callFunc3}))
                            end
                       end
                    end
                end
            end
            socketHelper:yjxd_selectShip(selectShipCall, tag)
        end
       local selbtn =  G_addBtn(self.bkg, self.layerNum, ccp(posx,self.bkgH/ 2 - 80), getlocal("ac_yjxd_btn_select"), "ac_yjxd_btn_yn.png", "ac_yjxd_btn_yn.png", selectCallback, {anchorCcp=ccp(0.5,0.5), childNum=2,tag = i, touchNum = 2})
       self.allBtns[i] = selbtn
       -- G_addWrapLb(self.bkg, ccp(posx, self.bkgH/ 2 - 30), getlocal("ac_yjxd_add_score"), G_getLS(22,18), 200, {anchorCcp=ccp(0.5, 0.5), lbType="center"})
    end
     --底部选择一个文本
     G_addWrapLb(self.bkg, ccp(self.bkgW/2, self.bkgH/ 2 - 200), getlocal("ac_yjxd_select_ship"), G_getLS(28,24), self.bkgW-200, {anchorCcp=ccp(0.5, 0.5), lbType="center"})
end

function acYjxdSelectDialog:dispose()

    for k,v in pairs(self.allBgs) do
        self.allBgs[k] = nil
    end
    self.allTabs = nil

    for k,v in pairs(self.allBtns) do
        self.allBtns[k] = nil
    end
    self.allBtns = nil
    self.bkg = nil 
    self.bkgW = nil 
    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer=nil
    end
    self = nil
    G_rp("public/acYjxd/acYjxdPlist3")
    
end