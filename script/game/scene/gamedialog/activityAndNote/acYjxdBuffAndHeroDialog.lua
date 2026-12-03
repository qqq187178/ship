-- --营救行动 选择界面 (buff、将领)已用
acYjxdBuffAndHeroDialog = commonDialog:new()

function acYjxdBuffAndHeroDialog:new()
    local nc={}
    setmetatable(nc, self)
    self.__index=self

    self.bgLayer = nil
    self.layerNum = nil 
    self.allBgs = {}
    self.allBtns = {}
    self.allIcon = {}
    self.allLb = {}
    G_ap("public/acYjxd/acYjxdPlist3")
    return nc
end 

function acYjxdBuffAndHeroDialog:initTableView()
    self:initTitle()
end

function acYjxdBuffAndHeroDialog:initTitle()
    if self.panelLineBg then
        self.panelLineBg:setVisible(false)
    end

    local vo = acYjxdVoApi:getAcVo()
    local cfg = vo.acCfg

    self.bkg = G_addSp_noPlist(self.bgLayer, "public/acYjxd/ac_yjxd_other_bg.jpg", ccp(G_VisibleSizeWidth*0.5,G_VisibleSizeHeight - 80), {anchorCcp=ccp(0.5,1), childNum=2})
    self.bkgW= self.bkg:getContentSize().width
    self.bkgH= self.bkg:getContentSize().height
    --判断随出来的东西是什么、
    if vo and  vo.themeInfo.showRewards ~= nil and SizeOfTable(vo.themeInfo.showRewards) > 0  then
        local firstchar = string.sub(vo.themeInfo.showRewards[1], 1, 1)
        if firstchar == "t" then
            self:addMainContentShip()
        elseif firstchar == "h" then
            self:addMainContentHero()
        elseif firstchar == "b" then
            self:addMainContentBuff()
        end

    end
end
--将
function acYjxdBuffAndHeroDialog:addMainContentHero()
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
        local heroCfg = vo.themeInfo.showRewards[i]
        local bgsp = G_addSp(self.bkg, ccp(posx, self.bkgH/ 2 + 200), "ac_yjxd_quality_"..cfg.heroList[heroCfg].quality..".png", {anchorCcp=ccp(0.5, 0.5)}) 
        self.allBgs[i] = bgsp
         --弹出将领的信息按钮
         local function heoCallback()
            local heroVo = acYjxdVoApi:getHeroVoForBest(heroCfg)
            acYjxdVoApi:showHeroInfoDialog("PanelPopup.png",CCSizeMake(600,800),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),nil,true,true,self.layerNum+1,heroVo)
         end
         G_addBtn(bgsp, self.layerNum, ccp(bgsp:getContentSize().width - 20 ,bgsp:getContentSize().height - 20), "", "new_info_btn.png", "new_info_btn_down.png", heoCallback, {anchorCcp=ccp(0.5,0.5), childNum=2,tag = i, touchNum = 2})   
         local iconSp = heroVoApi:getHeroIcon(heroCfg) 
         bgsp:addChild(iconSp)
         iconSp:setPosition(bgsp:getContentSize().width/2, bgsp:getContentSize().height/2 + 20)
         G_addSp(bgsp, ccp(bgsp:getContentSize().width/2, bgsp:getContentSize().height/2 + 20), "ac_yjxd_hero_kuang.png", {anchorCcp=ccp(0.5, 0.5)}) 
         local heroname = G_addWrapLb(bgsp, ccp(bgsp:getContentSize().width/2, 30), getlocal( heroVoApi:getHeroName(heroCfg)), G_getLS(22,18), 180, {anchorCcp=ccp(0.5, 0.5), lbType="center"})
         local destr = "ac_yjxd_hero_"..heroCfg
         G_addWrapLb(bgsp, ccp(bgsp:getContentSize().width/2, bgsp:getContentSize().height - 60), getlocal(destr), G_getLS(20,16), 180, {anchorCcp=ccp(0.5, 0.5), lbType="center"})
        local function selectCallback(tag)
            for k,v in pairs(self.allBtns) do
                self.allBtns[k]:setEnabled(false)
            end
            local function selectShipCall(fn, data)
                local ret, sData = base:checkServerData(data)
                if ret == true and sData.data.yjxd then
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
                               self.allIcon[k]:setVisible(false)
                               self.allLb[k]:setVisible(false)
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
                               for k,v in pairs(self.allIcon) do
                                    self.allIcon[k] = nil
                                end
                                for k,v in pairs(self.allLb) do
                                    self.allLb[k] = nil
                                end
                                acYjxdVoApi:updateData(sData.data.yjxd)
                                eventDispatcher:dispatchEvent("ac_yjxd_refresh_map")
                                self:close()
                           end
                           local callFunc3 = CCCallFunc:create(resetall)
                           self.allBgs[k]:runAction(G_getActionSequence({delay,spawn, callFunc2, delay2, callFunc3}))
                        end
                   end
                end
            end
            socketHelper:yjxd_selectItem(selectShipCall, tag)
        end
        local selbtn = G_addBtn(self.bkg, self.layerNum, ccp(posx,self.bkgH/ 2 - 80), getlocal("ac_yjxd_btn_select"), "ac_yjxd_btn_yn.png", "ac_yjxd_btn_yn.png", selectCallback, {anchorCcp=ccp(0.5,0.5), childNum=2,tag = i, touchNum = 2})
        self.allBtns[i] = selbtn
        local addicon = G_addSp(self.bkg, ccp(posx-20, self.bkgH/ 2 - 30), "acYjxd_item3.png", {anchorCcp=ccp(0.5, 0.5), scale = 0.5})
        self.allIcon[i] = addicon
        local addstr = "+"..tostring(cfg.cTypeScore[acYjxdVoApi:getCileiType()])
        local addlb = G_addWrapLb(self.bkg, ccp(posx+20, self.bkgH/ 2 - 30), addstr, G_getLS(22,18), 200, {anchorCcp=ccp(0.5, 0.5), lbType="center"})
        self.allLb[i] = addlb
    end
     --底部选择一个文本
     G_addWrapLb(self.bkg, ccp(self.bkgW/2, self.bkgH/ 2 - 200), getlocal("ac_yjxd_select_hero"), G_getLS(28,24), self.bkgW-200, {anchorCcp=ccp(0.5, 0.5), lbType="center"})
end

--buff
function acYjxdBuffAndHeroDialog:addMainContentBuff()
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
        local buffCfg = vo.themeInfo.showRewards[i]
        if type(buffCfg) ~= "table" then
            local buffspr = "ac_yjxd_quality_"..cfg.buffList[buffCfg].quality..".png"
            local bgsp = G_addSp(self.bkg, ccp(posx, self.bkgH/ 2 + 200), buffspr, {anchorCcp=ccp(0.5, 0.5)}) 
            self.allBgs[i] = bgsp 
            G_addSp(bgsp, ccp(bgsp:getContentSize().width/2, bgsp:getContentSize().height/2 - 10), "ac_yjxd_buff_bg.png", {anchorCcp=ccp(0.5, 0.5), childNum = 0})
            local iconSpstr = "buff"..cfg.buffList[buffCfg].showType..".png" 
            local iconSp = G_addSp(bgsp, ccp(bgsp:getContentSize().width/2, bgsp:getContentSize().height/2 - 10), iconSpstr, {anchorCcp=ccp(0.5, 0.5)})
            local namestr = "ac_yjxd_buff_name_"..cfg.buffList[buffCfg].showType
            local desstr = "ac_yjxd_buff_des_"..cfg.buffList[buffCfg].showType
            local desVaue = cfg.buffList[buffCfg].desValue
            local desValue2 = cfg.buffList[buffCfg].desValue2
            local buffName = G_addWrapLb(bgsp, ccp(bgsp:getContentSize().width/2, 30), getlocal(namestr), G_getLS(20,16), 170, {anchorCcp=ccp(0.5, 0.5), lbType="center"})
            local buffDes = G_addWrapLb(bgsp, ccp(bgsp:getContentSize().width/2, bgsp:getContentSize().height - 70), getlocal(desstr,{desVaue, desValue2}), G_getLS(20,16), 170, {anchorCcp=ccp(0.5, 0.5), lbType="center"})
        else
            local buffspr = "ac_yjxd_quality_"..cfg.cellList[acYjxdVoApi:getCid()].quality..".png"
            local bgsp = G_addSp(self.bkg, ccp(posx, self.bkgH/ 2 + 200), buffspr, {anchorCcp=ccp(0.5, 0.5)})
            self.allBgs[i] = bgsp
            local rd = FormatItem( {yjxd={{p2=1,index=1}}}, true ,true)[1]
            local sp1 = G_addItem(bgsp, self.layerNum, ccp(bgsp:getContentSize().width/2, bgsp:getContentSize().height/2 - 10), 100, rd,{anchorCcp=ccp(0.5, 0.5)})
            local numLb=GetTTFLabel(FormatNumber(buffCfg[2]),22)
            numLb:setAnchorPoint(ccp(1,0))
            numLb:setPosition(sp1:getContentSize().width-5,5)
            sp1:addChild(numLb)
            local buffName = G_addWrapLb(bgsp, ccp(bgsp:getContentSize().width/2, 30), getlocal("ac_yjxd_p2_name"), G_getLS(20,16), 170, {anchorCcp=ccp(0.5, 0.5), lbType="center"})

        end
        local function selectCallback(tag)
            for k,v in pairs(self.allBtns) do
                self.allBtns[k]:setEnabled(false)
            end
            local function selectShipCall(fn, data)
                local ret, sData = base:checkServerData(data)
                if ret == true and sData.data.yjxd then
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
                               self.allIcon[k]:setVisible(false)
                               self.allLb[k]:setVisible(false)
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
                               for k,v in pairs(self.allIcon) do
                                self.allIcon[k] = nil
                                end
                                for k,v in pairs(self.allLb) do
                                    self.allLb[k] = nil
                                end
                                acYjxdVoApi:updateData(sData.data.yjxd)
                                eventDispatcher:dispatchEvent("ac_yjxd_refresh_map")
                                self:close()
                           end
                           local callFunc3 = CCCallFunc:create(resetall)
                           self.allBgs[k]:runAction(G_getActionSequence({delay,spawn, callFunc2, delay2, callFunc3}))
                        end
                   end
                end
            end
            socketHelper:yjxd_selectItem(selectShipCall, tag)
        end

        local function battleselectCallback(tag)
            for k,v in pairs(self.allBtns) do
                self.allBtns[k]:setEnabled(false)
            end
            local function selectShipCall(fn, data)
                local ret, sData = base:checkServerData(data)
                if ret == true and sData.data.yjxd then
                    acYjxdVoApi:updateData(sData.data.yjxd)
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
                               self.allIcon[k]:setVisible(false)
                               self.allLb[k]:setVisible(false)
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
                               for k,v in pairs(self.allIcon) do
                                self.allIcon[k] = nil
                                end
                                for k,v in pairs(self.allLb) do
                                    self.allLb[k] = nil
                                end
                               eventDispatcher:dispatchEvent("ac_yjxd_refresh_map")
                               if sData.data.reward then
                                   FormatItem2(sData.data.reward, false, true)
                               end
                               self:close()
                           end
                           local callFunc3 = CCCallFunc:create(resetall)
                           self.allBgs[k]:runAction(G_getActionSequence({delay,spawn, callFunc2, delay2, callFunc3}))
                        end
                   end
                end
            end
            socketHelper:yjxd_selectReward(selectShipCall, tag)
        end
        if acYjxdVoApi:getCileiType() == 5 or acYjxdVoApi:getCileiType() == 7 then
           local selbtn =  G_addBtn(self.bkg, self.layerNum, ccp(posx,self.bkgH/ 2 - 80), getlocal("ac_yjxd_btn_select"), "ac_yjxd_btn_yn.png", "ac_yjxd_btn_yn.png", selectCallback, {anchorCcp=ccp(0.5,0.5), childNum=2,tag = i, touchNum = 2})
           self.allBtns[i] = selbtn
            local addicon = G_addSp(self.bkg, ccp(posx - 20, self.bkgH/ 2 - 30), "acYjxd_item3.png", {anchorCcp=ccp(0.5, 0.5), scale = 0.5})
            self.allIcon[i] = addicon
            local addstr = "+"..cfg.cTypeScore[acYjxdVoApi:getCileiType()]
            local  adlb = G_addWrapLb(self.bkg, ccp(posx + 20, self.bkgH/ 2 - 30), getlocal(addstr), G_getLS(22,18), 200, {anchorCcp=ccp(0.5, 0.5), lbType="center"})
            self.allLb[i] = adlb
        else
            local selbtn = G_addBtn(self.bkg, self.layerNum, ccp(posx,self.bkgH/ 2 - 80), getlocal("ac_yjxd_btn_select"), "ac_yjxd_btn_yn.png", "ac_yjxd_btn_yn.png", battleselectCallback, {anchorCcp=ccp(0.5,0.5), childNum=2,tag = i, touchNum = 2})
            self.allBtns[i] = selbtn
            local addicon = G_addSp(self.bkg, ccp(posx - 20, self.bkgH/ 2 - 30), "acYjxd_item2.png", {anchorCcp=ccp(0.5, 0.5), scale = 0.5})
            self.allIcon[i] = addicon
            local addstr = "+"..cfg.cellList[acYjxdVoApi:getCid()].winNums
            local addlb = G_addWrapLb(self.bkg, ccp(posx + 20, self.bkgH/ 2 - 30), getlocal(addstr), G_getLS(22,18), 200, {anchorCcp=ccp(0.5, 0.5), lbType="center"})
            self.allLb[i] = addlb
        end
    end
     --底部选择一个文本
     G_addWrapLb(self.bkg, ccp(self.bkgW/2, self.bkgH/ 2 - 200), getlocal("ac_yjxd_select_buff"), G_getLS(28,24), self.bkgW-200, {anchorCcp=ccp(0.5, 0.5), lbType="center"})
end

--船
function acYjxdBuffAndHeroDialog:addMainContentShip()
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
        local shipCfg = vo.themeInfo.showRewards[i]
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
                               self.allIcon[k]:setVisible(false)
                               self.allLb[k]:setVisible(false)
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
                               for k,v in pairs(self.allIcon) do
                                self.allIcon[k] = nil
                                end
                                for k,v in pairs(self.allLb) do
                                    self.allLb[k] = nil
                                end
                                acYjxdVoApi:updateData(sData.data.yjxd)
                                eventDispatcher:dispatchEvent("ac_yjxd_refresh_map")
                                self:close()
                           end
                           local callFunc3 = CCCallFunc:create(resetall)
                           self.allBgs[k]:runAction(G_getActionSequence({delay,spawn, callFunc2, delay2, callFunc3}))
                        end
                   end
                end
            end
            socketHelper:yjxd_selectItem(selectShipCall, tag)
        end
        local selbtn = G_addBtn(self.bkg, self.layerNum, ccp(posx,self.bkgH/ 2 - 80), getlocal("ac_yjxd_btn_select"), "ac_yjxd_btn_yn.png", "ac_yjxd_btn_yn.png", selectCallback, {anchorCcp=ccp(0.5,0.5), childNum=2,tag = i, touchNum = 2})
        self.allBtns[i] = selbtn
        local addicon = G_addSp(self.bkg, ccp(posx - 20, self.bkgH/ 2 - 30), "acYjxd_item3.png", {anchorCcp=ccp(0.5, 0.5), scale = 0.5})
        self.allIcon[i] = addicon
        local addstr = "+"..tostring(cfg.cTypeScore[acYjxdVoApi:getCileiType()])
        local addlb =  G_addWrapLb(self.bkg, ccp(posx + 20, self.bkgH/ 2 - 30), getlocal(addstr), G_getLS(22,18), 200, {anchorCcp=ccp(0.5, 0.5), lbType="center"})
        self.allLb[i] = addlb
    end
     --底部选择一个文本
     G_addWrapLb(self.bkg, ccp(self.bkgW/2, self.bkgH/ 2 - 200), getlocal("ac_yjxd_select_ship"), G_getLS(28,24), self.bkgW-200, {anchorCcp=ccp(0.5, 0.5), lbType="center"})
end

function acYjxdBuffAndHeroDialog:dispose()
    for k,v in pairs(self.allBgs) do
        self.allBgs[k] = nil
    end
    self.allTabs = nil

    for k,v in pairs(self.allBtns) do
        self.allBtns[k] = nil
    end
    self.allBtns = nil
    for k,v in pairs(self.allBgs) do
        self.allBgs[k] = nil
    end
    self.allTabs = nil

    for k,v in pairs(self.allBtns) do
        self.allBtns[k] = nil
    end
    self.allBtns = nil
    for k,v in pairs(self.allIcon) do
        self.allIcon[k] = nil
    end

    self.allIcon = nil
    for k,v in pairs(self.allLb) do
        self.allLb[k] = nil
    end
    self.allLb = nil
    self.bkg = nil 
    self.bkgW = nil 
    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer=nil
    end
    self = nil
    G_rp("public/acYjxd/acYjxdPlist3")
    
end