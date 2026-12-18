const path = require('path');

module.exports = (env) => {
  const isProduction = env && env.production;

  return {
    entry: {
      index: path.resolve(__dirname, 'Components', 'index.js')
    },
    output: {
      path: path.resolve(__dirname, 'public'),
      filename: '[name].[contenthash].bundle.js',
      library: 'udcomponent',
      libraryTarget: 'var',
      clean: {
        keep: /\.ps1$/
      }
    },
    module: {
      rules: [
        {
          test: /\.(js|jsx)$/,
          exclude: /node_modules/,
          loader: 'babel-loader'
        },
        {
          test: /\.css$/,
          use: ['style-loader', 'css-loader']
        }
      ]
    },
    externals: {
      react: 'react',
      'react-dom': 'reactdom'
    },
    resolve: {
      extensions: ['.js', '.jsx']
    },
    mode: isProduction ? 'production' : 'development',
    devtool: isProduction ? false : 'source-map'
  };
};

