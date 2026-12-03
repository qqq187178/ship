acGoodGiftLigatureVo = activityVo:new()

function acGoodGiftLigatureVo:new()
    local nc = {}
    setmetatable(nc, self)
    self.__index = self

    require "luascript/script/config/gameconfig/hllxCfg"
    -- self.b = 0
    -- self.rl = {0, 0, 0, 0, 0, 0, 0, 0}
    -- self.task = {
    --     {1, 0}, {1, 0}, {1, 0}, {1, 0}, {1, 0}, {1, 0}, {1, 0}, {1, 0}, {1, 0},
    --     {1, 0}, {1, 0}, {1, 0}, {1, 0}, {1, 0}, {1, 0}, {1, 0}
    -- }
    self.lineTask = { -- 每行线对应的任务
        [1] = {
            [1] = {1, 2},
            [2] = {1, 5},
            [3] = {2, 3},
            [4] = {2, 6},
            [5] = {3, 4},
            [6] = {3, 7},
            [7] = {1, 2, 3, 4},
            [8] = {4, 8}
        },
        [2] = {
            [1] = {5, 6},
            [2] = {5, 9},
            [3] = {6, 7},
            [4] = {6, 10},
            [5] = {7, 8},
            [6] = {7, 11},
            [7] = {5, 6, 7, 8},
            [8] = {8, 12}
        },
        [3] = {
            [1] = {9, 10},
            [2] = {9, 13},
            [3] = {10, 11},
            [4] = {10, 14},
            [5] = {11, 12},
            [6] = {11, 15},
            [7] = {9, 10, 11, 12},
            [8] = {12, 16}
        },
        [4] = {
            [1] = {13, 14},
            [2] = {1, 5, 9, 13},
            [3] = {14, 15},
            [4] = {2, 6, 10, 14},
            [5] = {15, 16},
            [6] = {3, 7, 11, 15},
            [7] = {13, 14, 15, 16},
            [8] = {4, 8, 12, 16}
        }
    }
    return nc
end

function acGoodGiftLigatureVo:updateSpecialData(data)
    if data ~= nil then
        if data.cfg then
            self.version = data.cfg
            if not self.acCfg then
                self.acCfg = hllxCfg["cfg"..data.cfg]
                self.appear = self.acCfg.version
            end
        end

        if (data.b) then -- 是否领取大奖  0:未领取  1:已领取
            self.b = data.b
        end

        if (data.rl) then -- rewardList领奖标识  0:未领奖  1:已领奖
            self.rl = data.rl
        end

        if (data.task) then -- 任务数据 [1,0] 数组第一位 任务进度 数组第二位 0:未领奖  1:已领奖
            self.task = data.task
        end

    end
end


