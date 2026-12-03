acDouble11Tab2 ={}
function acDouble11Tab2:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    self.bgLayer=nil
    self.layerNum=nil
    self.tv = nil
    self.showIdx =nil
    self.lList={}
    self.List={}
    self.switchTab={}
    self.upLayer=nil
    self.curSellTab={}
    self.pageFlagPosXTb={}
    self.curPageFlag=nil
    self.version =1
    return nc;

end
function acDouble11Tab2:init(layerNum)
    self:secondSocket()
    self.bgLayer=CCLayer:create()
    self.layerNum = layerNum
    self.version = acDouble11VoApi:getVersion()
    self.switchTab,self.showIdx =acDouble11VoApi:getSwitchTab()   --目前是假数据     需要根据后台返回告知几个开启，具体开启是什么
    self:initAllDialog()

    return self.bgLayer
end


function acDouble11Tab2:secondSocket( )
    if acDouble11VoApi:isInTime( ) then
      self.isbeginS=false
      local otherData,shop = acDouble11VoApi:returWhiPanicShop( ) --    根据配置 时间  自己计算 进入游戏时当前的抢购商店为第几个
      local function getRawardCallback(fn,data)
        local ret,sData = base:checkServerData(data)
        if ret==true then
            if sData and sData.data and sData.data.double11 then
                if sData.data.double11.buyshop then
                     acDouble11VoApi:setbuyShopNums(sData.data.double11.buyshop)
                end
            end
        end
      end
      socketHelper:double11PanicBuying( getRawardCallback,"getbuyShop")
    end
end


function acDouble11Tab2:initAllDialog( )
    local function nilFun(hd,fn,idx)
    end
    local bigBg =LuaCCScale9Sprite:createWithSpriteFrameName("double11_bkg_tab2.png",CCRect(10,10,1,1),nilFun)
    bigBg:setContentSize(CCSizeMake(G_VisibleSizeWidth-60, G_VisibleSizeHeight-280))
    bigBg:setAnchorPoint(ccp(0,0))
    bigBg:setPosition(ccp(30,30))
    self.bgLayer:addChild(bigBg)



    for i=1,self.showIdx do
        local atDialog=acDouble11SellDialog:new(self)
        local layer=atDialog:init(self.layerNum,i,1)
        self.bgLayer:addChild(layer,1)

        layer:setPosition(ccp(0,0))

        self.lList[i]=layer
        self.List[i]=atDialog
    end

    require "luascript/script/componet/pageDialog"
    self.upLayer=pageDialog:new()
    local page=1
    local isShowBg=false
    local isShowPageBtn=false
    local function onPage(topage)
        self.curSellTab=self.List[topage]
    end
    local posY = G_VisibleSizeHeight*0.4
    local leftBtnPos=ccp(40,posY)
    local rightBtnPos=ccp(self.bgLayer:getContentSize().width-40,posY)
    local specialTb = {}
    specialTb[1] =true
    specialTb[2] =2
    specialTb[3] ={}
    specialTb[3][1] ="double11"
    specialTb[3][2] =self.showIdx
    self.upLayer:create("panelItemBg.png",CCSizeMake(G_VisibleSizeWidth,0),CCRect(20, 20, 10, 10),self.bgLayer,ccp(0,40),self.layerNum,page,self.lList,isShowBg,isShowPageBtn,onPage,leftBtnPos,rightBtnPos,nil,nil,nil,nil,nil,specialTb)--iconStr = "double11_pic_"..k
    self.curSellTab=self.List[1]

    local maskSpHeight=self.bgLayer:getContentSize().height-133
    for k=1,3 do
        local leftMaskSp=CCSprite:createWithSpriteFrameName("maskBgLeftUse.png")
        leftMaskSp:setAnchorPoint(ccp(0,0))
        leftMaskSp:setPosition(0,38)
        leftMaskSp:setScaleY(maskSpHeight/leftMaskSp:getContentSize().height)
        self.bgLayer:addChild(leftMaskSp,6)

        local rightMaskSp=CCSprite:createWithSpriteFrameName("maskBgLeftUse.png")
        rightMaskSp:setFlipX(true)
        rightMaskSp:setAnchorPoint(ccp(0,0))
        rightMaskSp:setPosition(self.bgLayer:getContentSize().width-rightMaskSp:getContentSize().width,38)
        rightMaskSp:setScaleY(maskSpHeight/rightMaskSp:getContentSize().height)
        self.bgLayer:addChild(rightMaskSp,6)
    end

end
function acDouble11Tab2:tick( )
    if self.showIdx then
        for i=1,self.showIdx do
            if self.lList[i] then
                self.List[i]:tick()
            end
        end
    end
end

function acDouble11Tab2:dispose( )
    
    self.bgLayer=nil
    self.layerNum=nil
    self.tv = nil
    self.showIdx =nil
    self.lList={}
    self.List={}
    self.switchTab={}
    self.upLayer=nil
    self.curSellTab={}
    self.pageFlagPosXTb={}
    self.curPageFlag=nil
    self.version =nil
end