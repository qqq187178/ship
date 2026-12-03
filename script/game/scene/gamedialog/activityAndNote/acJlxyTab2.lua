acJlxyTab2 = {}

function acJlxyTab2:new()
    local nc={}
    setmetatable(nc, self)
    self.__index=self

    return nc
end

function acJlxyTab2:init(layerNum,parent)
    self.bgLayer=CCLayer:create()
    self.layerNum=layerNum
    self.parent=parent
    self:initTableView()
    return self.bgLayer
end

function acJlxyTab2:initTableView()
    local cfg = heroCollegeVoApi:getConfig()
    local banner = G_addSp_noPlist(self.bgLayer,"public/acJlxy/ac_jlxy_banner.jpg",ccp(320,G_SH-80),{anchorCcp=ccp(0.5,1),chlidNum=0})
    banner:setTouchPriority(-(self.layerNum-1)*20-5)

    self.nextRefreshTime = heroCollegeVoApi:getNextRefreshTime()

    local timeLbY = G_SH-187
    self.refreshTimeLb = G_addWrapLb(self.bgLayer, ccp(G_SW/2, timeLbY), "", G_getLS(20, 18), G_SW-40, {anchorCcp=ccp(0.5, 0.5), lbType="center",chlidNum=1})   

    G_addInfoBtn(self.bgLayer, self.layerNum, ccp(G_SW-53, timeLbY), 4, "ac_jlxy_info",{anchorCcp=ccp(0.5,0.5)})

    G_addSp(self.bgLayer,ccp(G_SW-80,G_SH-420),"ac_jlxy_lbBg2.png",{anchorCcp=ccp(0.5,0.5)})
    local lxxz = FormatItem(cfg.shopProp)[1]
    G_addItem(self.bgLayer,self.layerNum,ccp(G_SW-120,G_SH-420),60,lxxz,{anchorCcp=ccp(0.5,0.5),isNoBg=true})
    self.dbNum = bagVoApi:getItemNumId(866)
    self.dbNumLb = G_addLb(self.bgLayer,ccp(G_SW-80,G_SH-420),""..self.dbNum,20,{anchorCcp=ccp(0,0.5)})

    local function callFun(cell,idx,cellH)
        self:tvHandler(cell,idx,cellH)
    end
    local function callFun2(isMoved)
        self.isMoved = isMoved
    end
    self.tv = G_addTv(self.bgLayer,ccp(0,0),self.layerNum,CCSizeMake(G_SW,G_SH-450),callFun,callFun2,170,math.ceil(#cfg.shopList/4),{anchorCcp=ccp(0,0)})
    local function refreshEventListener(event,data)
        self.dbNum = bagVoApi:getItemNumId(866)
        self.dbNumLb:setString(""..self.dbNum)
    end
    self.eventListener = refreshEventListener
    eventDispatcher:addEventListener("jlxy.refreshDb",refreshEventListener)
end

function acJlxyTab2:tvHandler(cell,idx,cellH)
    local cfg = heroCollegeVoApi:getConfig()
    for i=1,4,1 do
        local centerX = 160*i-80
        local curCfg = cfg.shopList[idx*4+i]
        if curCfg == nil then
            break
        end
        G_addSp(cell,ccp(centerX,cellH/2),"ac_jlxy_itemBg.png",{anchorCcp=ccp(0.5,0.5)})
        G_addItem(cell,self.layerNum,ccp(centerX,cellH/2+25),80,FormatItem(curCfg.shopProp)[1],{anchorCcp=ccp(0.5,0.5),isShowNum=true})

        local buyFunc = function()
            if FormatItem(curCfg.cost)[1].num > self.dbNum then
                smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("ac_jlxy_lxxzbz"),28)
            else
                local function selectCallBack(selectNum)
                    if selectNum > 0 then
                        local function buyCallBack(fn,data)
                            local ret,sData=base:checkServerData(data)
                            if ret==true and sData.data.hero and sData.data.hero.ainfo then
                                heroCollegeVoApi:formatData(sData.data.hero.ainfo)

                                bagVoApi:useItemNumId(866,FormatItem(curCfg.cost)[1].num*selectNum)
                                self.dbNum = bagVoApi:getItemNumId(866)
                                self.dbNumLb:setString(""..self.dbNum)

                                local recordPoint=self.tv:getRecordPoint()
                                self.tv:reloadData()
                                self.tv:recoverToRecordPoint(recordPoint)

                                G_dadian2("ac_jlxy_buy_"..curCfg.index,selectNum)
                                if sData.data.reward then
                                    FormatItem2(sData.data.reward,true,true)
                                end
                            end
                        end
                        socketHelper:jlxy_exchange(curCfg.index,selectNum,buyCallBack)
                    end
                end
                local costItem = {num = FormatItem(curCfg.cost)[1].num,pic = FormatItem(curCfg.cost)[1].pic}
                local btnStr = getlocal("code_gift")
                local btnPic = "newUI_btn2.png"
                local totalTimes = curCfg.buyLimit
                local buyTimes = heroCollegeVoApi:getShopBuyTime()
                local curTimes = totalTimes-buyTimes[curCfg.index]
                local selectNumMax = math.floor(self.dbNum / FormatItem(curCfg.cost)[1].num)
                selectNumMax = math.min(selectNumMax,curTimes)
                local selectNumMin = selectNumMax > 0 and 1 or selectNumMax
                require "luascript/script/game/scene/gamedialog/crossDrill/crossDrillShopBuySD"
                local shopItem = FormatItem(curCfg.shopProp)[1]
                local td = crossDrillShopBuySD:new(shopItem,selectCallBack,selectNumMax,costItem,selectNumMin,btnStr,btnPic)
                local params = {layerNum = self.layerNum+1, titleStr = getlocal("code_gift"), width = 560, height = 380}
                td:init(params)
            end
        end
        local cost = FormatItem(curCfg.cost)[1]
        local btn,btnmenu,btnlb = G_addBtn(cell,self.layerNum,ccp(centerX,0),""..cost.num,"ac_jlxy_shopBtn.png","ac_jlxy_shopBtn.png",buyFunc,{anchorCcp=ccp(0.5,0)})
        if cost.num > self.dbNum then
            btnlb:setColor(G_ColorRed)
        end
        G_addItem(cell,self.layerNum,ccp(centerX-40,18),30,cost,{anchorCcp=ccp(0.5,0.5),isNoBg=true})
        local totalTimes = curCfg.buyLimit
        local buyTimes = heroCollegeVoApi:getShopBuyTime()
        if buyTimes[curCfg.index] == nil then
            buyTimes[curCfg.index] = 0
        end
        local curTimes = totalTimes-buyTimes[curCfg.index]
        G_addLb(cell,ccp(centerX,cellH/2-30),curTimes.."/"..totalTimes,18,{anchorCcp=ccp(0.5,0.5)})
        if curTimes == 0 then
            btn:setEnabled(false)
        end
    end
end
-- 刷新商店数据
function acJlxyTab2:refreshShopData()
    if self.tv then
        self.tv:reloadData()
    end
end

function acJlxyTab2:tick()
    -- 刷新倒计时
    if self and self.refreshTimeLb and tolua.cast(self.refreshTimeLb, "CCLabelTTF") and self.nextRefreshTime then
        local leftRefreshTime = self.nextRefreshTime - base.serverTime
        if leftRefreshTime <= 0 then
            self.nextRefreshTime = heroCollegeVoApi:getNextRefreshTime() + heroCollegeVoApi:getConfig("circulateDay")*86400
            heroCollegeVoApi:resetShopBuyNum()
        end

        local leftTimeStr = G_getCountdownTimeStr(self.nextRefreshTime-base.serverTime)
        self.refreshTimeLb:setString(getlocal("ac_gpsj_lb10", {leftTimeStr}))
    end
end

function acJlxyTab2:dispose()
    eventDispatcher:removeEventListener("jlxy.refreshDb",self.eventListener)
    self.layerNum = nil
    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer=nil
    end
    self = nil
end