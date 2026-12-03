-- 营救行动 编队界面
acYjxdEiditDialog = commonDialog:new()

function acYjxdEiditDialog:new()
    local nc={}
    setmetatable(nc, self)
    self.__index=self

    self.bgLayer = nil
    self.layerNum = nil 
    self.allNums ={}
    self.allHero = {}
    self.allHeroBtn = {}
    self.shipred = {}
    self.herored = {}
    self.useShipNum = nil 
    self.useHeroNum = nil 
    self.shipBgs = {}
    return nc
end 

function acYjxdEiditDialog:initTableView()
    self:initTitle()
    -- acYjxdVoApi:cleanShipInfo()
    -- acYjxdVoApi:cleanHeroInfo()
end

function acYjxdEiditDialog:initTitle()
    if self.panelLineBg then
        self.panelLineBg:setVisible(false)
    end
    local vo = acYjxdVoApi:getAcVo()
    local cfg = vo.acCfg
    self.fleetinfo = {{},{},{},{},{},{}}
    self.hero ={0,0,0,0,0,0}

    self.useShipNum = 0
    self.useHeroNum = 0
    self.cileShipInfo = {0,0,0,0,0,0}
    self.cileHeroInfo = {0,0,0,0,0,0}
    --背景
    local bkg = G_addSp_noPlist(self.bgLayer, "public/acYjxd/ac_yjxd_eidit_bg.jpg", ccp(G_VisibleSizeWidth*0.5,G_VisibleSizeHeight - 80), {anchorCcp=ccp(0.5,1), childNum=2})
    local bkgW=bkg:getContentSize().width
    local bkgH=bkg:getContentSize().height
    local postTb = {{224,795}, {354, 730}, {484, 665}, {156, 593}, {286, 528}, {412, 463}}

    local function selectShip(shipId, locNum)
        self:selectShip(shipId, locNum)
    end
    local function setheroCallBack(heroId, locNum)
        self:selectHero(heroId, locNum)
    end
    for i = 1 , 6 do
        local function selectCallBack(tag)
            if self.cileShipInfo[tag] == 1 then
                local shipid = acYjxdVoApi:getShipInformationPost(tag)
                acYjxdVoApi:setShipInformation(shipid,0)
                acYjxdVoApi:setShipInformationPost(tag, "")
                self.allNums[tag]:removeAllChildrenWithCleanup(true)
                local vo = acYjxdVoApi:getAcVo()
                local cfg = vo.acCfg
                local soliderNum = 0
                self.fleetinfo[tag][2] = soliderNum
                self.fleetinfo[tag][1] = ""
                self.fleetinfo[tag] = {}
                self.allHeroBtn[tag]:setEnabled(false)
                self.allHeroBtn[tag]:setVisible(false)
                self.allHero[tag]:setVisible(false)
                self.cileShipInfo[tag] = 0
                self.useShipNum = self.useShipNum  - 1

                if self.cileHeroInfo[tag] == 1 then
                    local heroid = acYjxdVoApi:getHeroInformationPost(tag)
                    acYjxdVoApi:setHeroInformation(heroid ,0)
                    acYjxdVoApi:setHeroInformationPost(tag, "")
                    self.allHero[tag]:removeAllChildrenWithCleanup(true)
                    self.cileHeroInfo[tag] = 0
                    self.useHeroNum = self.useHeroNum -1
                end
                if self.useShipNum <= 0 then
                    self.attackBtn:setEnabled(false)
                end
                self.shipBgs[tag]:setOpacity(255)
                self:setShipRed()
                self:setHeroRed()

            else
                require "luascript/script/game/scene/gamedialog/activityAndNote/acYjxdEidterShipSmallDialog"
                local sDialog = acYjxdEidterShipSmallDialog:new()
                sDialog:init(self.layerNum + 1, selectShip, tag)
            end
        end
        local shipbg = G_addSp(bkg, ccp(postTb[i][1], postTb[i][2]), "ac_yjxd_eidit_postbg.png", {anchorCcp=ccp(0.5, 0.5)})
        self.shipBgs[i] = shipbg
        local shipredicon = G_addSp(shipbg, ccp(shipbg:getContentSize().width - 20, 92), "newNumBg.png",{scale=1})
        self.shipred[i] = shipredicon
        local numSpstr = "ac_yjxd_eidir_num_"..i..".png"
        local numSpbtn = G_addBtn(shipbg, self.layerNum, ccp(shipbg:getContentSize().width /2 , shipbg:getContentSize().height /2), "", numSpstr, numSpstr, selectCallBack,{anchorCcp=ccp(0.5,0.5),  tag = i ,childNum=2,touchNum = 2})
        local numSp =  G_addSp(shipbg, ccp(shipbg:getContentSize().width /2 , shipbg:getContentSize().height /2), numSpstr, {anchorCcp=ccp(0.5, 0.5),childNum=3})
        numSp:setOpacity(0)
        self.allNums[i] = numSp

        local function selectHeroCallBack(tag)
            if self.cileHeroInfo[tag] == 1 then
                local heroid = acYjxdVoApi:getHeroInformationPost(tag)
                acYjxdVoApi:setHeroInformation(heroid ,0)
                acYjxdVoApi:setHeroInformationPost(tag, "")
                self.allHero[tag]:removeAllChildrenWithCleanup(true)
                self.cileHeroInfo[tag] = 0
                self.useHeroNum = self.useHeroNum -1
                self:setHeroRed()
            else
                require "luascript/script/game/scene/gamedialog/activityAndNote/acYjxdEidterHeroSmallDialog"
                local sDialog = acYjxdEidterHeroSmallDialog:new()
                sDialog:init(self.layerNum + 1, setheroCallBack, tag)
            end
        end

        local heroSpbtn = G_addBtn(shipbg, self.layerNum, ccp(shipbg:getContentSize().width /2 , shipbg:getContentSize().height /2 + 100), "", "ac_yjxd_eidit_empty_hero.png", "ac_yjxd_eidit_empty_hero.png", selectHeroCallBack,{anchorCcp=ccp(0.5,0.5),  tag = i ,childNum=2,touchNum = 2})
        local heroSp =  G_addSp(shipbg, ccp(shipbg:getContentSize().width /2 , shipbg:getContentSize().height /2 + 100), "ac_yjxd_eidit_empty_hero.png", {anchorCcp=ccp(0.5, 0.5),childNum=3})
        local heroredicon = G_addSp(shipbg, ccp(shipbg:getContentSize().width/ 2 + 25, shipbg:getContentSize().height /2 + 125), "newNumBg.png",{scale=1, childNum= 5})
        self.herored[i] = heroredicon
       
        heroSpbtn:setOpacity(0)
        heroSpbtn:setEnabled(false)
        self.allHeroBtn[i] = heroSpbtn
        self.allHero[i] = heroSp
        heroSp:setVisible(false)

        heroSpbtn:setVisible(false)
    end
    self:setHeroRed()
    local function attackCallback()
        local function attackResultCall(fn, data)
            local ret, sData = base:checkServerData(data)
            if ret == true then
                if  sData.data.yjxd then
                    acYjxdVoApi:updateData(sData.data.yjxd)
                end
                if sData.data.report then
                    local dateTb={}
                    dateTb.data={}
                    dateTb.data.report=sData.data.report
                    dateTb.battleType=13
                    dateTb.displayFlag=true
                    battleScene:initData(dateTb, self.layerNum +1)
                    self:close()
                end
            end
        end
        socketHelper:yjxd_battle(attackResultCall, acYjxdVoApi:getAid(), acYjxdVoApi:getCid(), self.hero,self.fleetinfo)    
     end
     self.attackBtn = G_addBtn(bkg, self.layerNum, ccp(bkg:getContentSize().width/2, G_isIPad(250, 150)), getlocal("ac_yjxd_btn_attack"), "ac_yjxd_btn_yn.png", "ac_yjxd_btn_yn.png", attackCallback, {anchorCcp=ccp(0.5,0.5), childNum=2,touchNum = 2})
     -- 添加战损描述文本 
     G_addWrapLb(bkg, ccp(bkg:getContentSize().width/2, G_isIPad(340, 240)), getlocal("ac_yjxd_zhansun_des"), G_getLS(22, 18), 580, {anchorCcp=ccp(0.5, 1), lbType="center"})

       -- 保存阵型新加
    for i = 1, 6 do
        local shipid = acYjxdVoApi:getShipInformationPost(i)
        if shipid ~= nil and shipid ~= "" then
            if vo.shipsNum[shipid] == nil or vo.shipsNum[shipid] <= 0 then
                acYjxdVoApi:setShipInformation(shipid,0)
                acYjxdVoApi:setShipInformationPost(i, "")
                self.allNums[i]:removeAllChildrenWithCleanup(true)
                local vo = acYjxdVoApi:getAcVo()
                local cfg = vo.acCfg
                local soliderNum = 0
                self.fleetinfo[i][2] = soliderNum
                self.fleetinfo[i][1] = ""
                self.fleetinfo[i] = {}
                self.allHeroBtn[i]:setEnabled(false)
                self.allHeroBtn[i]:setVisible(false)
                self.allHero[i]:setVisible(false)
                self.cileShipInfo[i] = 0
                --self.useShipNum = self.useShipNum  - 1
                self:setShipRed()

                local heroid = acYjxdVoApi:getHeroInformationPost(i)
                if heroid ~= nil or heroid ~= "" then
                    acYjxdVoApi:setHeroInformation(heroid ,0)
                    acYjxdVoApi:setHeroInformationPost(i, "")
                    self.allHero[i]:removeAllChildrenWithCleanup(true)
                    self.cileHeroInfo[i] = 0
                    --self.useHeroNum = self.useHeroNum -1
                    self:setHeroRed()
                end
            else
                self:selectShip(shipid, i)
            end
        end
        
        local heroid = acYjxdVoApi:getHeroInformationPost(i)
        if heroid ~= nil and heroid ~= "" then
            self:selectHero(heroid, i)
        end
    end

     if self.useShipNum <= 0 then
        self.attackBtn:setEnabled(false)
     end
end

function acYjxdEiditDialog:selectShip(shipId, locNum)
    acYjxdVoApi:setShipInformation(shipId,1)
    acYjxdVoApi:setShipInformationPost(locNum, shipId)
    self.useShipNum = self.useShipNum + 1
    self.attackBtn:setEnabled(true)
    self.allNums[locNum]:removeAllChildrenWithCleanup(true)
    local vo = acYjxdVoApi:getAcVo()
    local cfg = vo.acCfg
    local soliderNum = vo.shipsNum[shipId]
    self.fleetinfo[locNum][2] = soliderNum
    self.cileShipInfo[locNum] = 1
    self.allHeroBtn[locNum]:setEnabled(true)
    self.allHeroBtn[locNum]:setVisible(true)
    self.allHero[locNum]:setVisible(true)
    self.shipBgs[locNum]:setOpacity(0)
    local tid = tonumber(RemoveFirstChar(shipId))
    self.fleetinfo[locNum][1] = RemoveFirstChar(shipId)

    self:setShipRed()
    self:setHeroRed()
    local shipTb = tankCfg[tid]
    --读取配置
    tid = GetTankOrderByTankId(tid)
    local shipsp
    if vo.boatskin[shipId] == nil then
        local path = "boatImage/pressedPkg/newBoat/boat"..tid.."Image"
        G_ap(path, 1)
        shipsp = tankVoApi:getFleetPicSp(shipId, nil, 3, nil, nil, true)
    else
        boatSkinVoApi:loadInfoSkinPlist(shipId)
        local shipspstr = boatSkinVoApi:getFleetPicWithSkin(3,shipId,vo.boatskin[shipId])
        shipsp = CCSprite:createWithSpriteFrameName(shipspstr)
    end
    shipsp:setScale(0.6)
    self.allNums[locNum]:addChild(shipsp, 2)
    shipsp:setPosition(ccp(self.allNums[locNum]:getContentSize().width/2,  self.allNums[locNum]:getContentSize().height/2))
end

function acYjxdEiditDialog:selectHero(Hero, locNum)
    acYjxdVoApi:setHeroInformation(Hero ,1)
    acYjxdVoApi:setHeroInformationPost(locNum, Hero)
    self.allHero[locNum]:removeAllChildrenWithCleanup(true)
    local vo = acYjxdVoApi:getAcVo()
    local cfg = vo.acCfg
    self.hero[locNum] = Hero
    self.useHeroNum = self.useHeroNum + 1

    self.cileHeroInfo[locNum] = 1
    self:setHeroRed()
    --去掉头
    local iconSp = heroVoApi:getHeroIcon(cfg.heroList[Hero].hero) 
    self.allHero[locNum]:addChild(iconSp)
    iconSp:setScale(0.5)
    iconSp:setPosition(self.allHero[locNum]:getContentSize().width/2, self.allHero[locNum]:getContentSize().height/2)
end

function acYjxdEiditDialog:updateUI()
    local vo = acYjxdVoApi:getAcVo()
    local cfg = vo.acCfg
end

function acYjxdEiditDialog:setShipRed()
    local vo = acYjxdVoApi:getAcVo()
    local cfg = vo.acCfg
    for i = 1 , 6 do
        local shipid = acYjxdVoApi:getShipInformationPost(i)
        if shipid ~= nil and shipid ~= "" then
            self.shipred[i]:setVisible(false)

        else
            if self.useShipNum >= SizeOfTable(vo.ships) - acYjxdVoApi:getDeadShip() then
                self.shipred[i]:setVisible(false)
            else
                self.shipred[i]:setVisible(true)
            end
        end
        
    end
end


function acYjxdEiditDialog:setHeroRed()
    local vo = acYjxdVoApi:getAcVo()
    local cfg = vo.acCfg
    for i = 1 , 6 do
        local heroid = acYjxdVoApi:getHeroInformationPost(i)
        if heroid ~= nil and heroid ~= "" then
            self.herored[i]:setVisible(false)
        else
            if self.useHeroNum >= SizeOfTable(vo.hero) then
                self.herored[i]:setVisible(false)
            else
                self.herored[i]:setVisible(true)
            end
        end
        local shipid = acYjxdVoApi:getShipInformationPost(i)
        if shipid == nil or shipid == "" then
            self.herored[i]:setVisible(false)
        end

    end
end

function acYjxdEiditDialog:dispose()
    -- acYjxdVoApi:cleanShipInfo()
    -- acYjxdVoApi:cleanHeroInfo()
    for k,v in pairs(self.allNums) do
        self.allNums[k] = nil
    end
    self.allNums = nil
    self.attackBtn = nil
    self.useShipNum = nil 
    self.useHeroNum = nil
    for k,v in pairs(self.shipBgs) do
        self.shipBgs[k] = nil
    end
    self.shipBgs = nil
    for k,v in pairs(self.allHero) do
        self.allHero[k] = nil
    end

    self.allHero = nil

    for k,v in pairs(self.shipred) do
        self.shipred[k] = nil
    end
    self.shipred = nil

    for k,v in pairs(self.allHeroBtn) do
        self.allHeroBtn[k] = nil
    end
    self.allHeroBtn = nil

    for k,v in pairs(self.herored) do
        self.herored[k] = nil
    end
    self.herored = nil
    self.cileInfo = nil
    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer=nil
    end
    self = nil
    
end